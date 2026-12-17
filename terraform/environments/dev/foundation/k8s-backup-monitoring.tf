locals {
  backup_name     = "blogapp-dev-backup"
  backup_slack    = "/blogapp/dev/backup/slack-webhook"
  backup_handlers = toset(["monitor", "notify"])
  backup_base     = "arn:aws:ssm:${var.aws_region}:${var.aws_account_id}:parameter"
  backup_alarms = {
    BackupMonitorHeartbeat = "Monitor heartbeat missing for two evaluations"
    BackupIncomplete       = "Latest backup incomplete after upload grace"
    BackupStale            = "Backup older than seven hours"
    BackupCritical         = "No complete backup or older than twelve hours"
  }
}

resource "aws_ssm_parameter" "backup_maintenance" {
  name        = "/blogapp/dev/backup/maintenance-until"
  type        = "String"
  value       = "0"
  description = "UTC epoch seconds, 0 disables maintenance. Max 24h."
  lifecycle {
    ignore_changes = [value]
  }
}

resource "aws_sns_topic" "backup" {
  name = "${local.backup_name}-alerts"
}

resource "aws_sns_topic_policy" "backup" {
  arn = aws_sns_topic.backup.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "cloudwatch.amazonaws.com" }
      Action    = "sns:Publish"
      Resource  = aws_sns_topic.backup.arn
      Condition = {
        StringEquals = { "aws:SourceAccount" = var.aws_account_id }
        ArnLike      = { "aws:SourceArn" = "arn:aws:cloudwatch:${var.aws_region}:${var.aws_account_id}:alarm:${local.backup_name}-*" }
      }
    }]
  })
}

resource "aws_iam_role" "backup_lambda" {
  for_each = local.backup_handlers
  name     = "${local.backup_name}-${each.key}"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "lambda.amazonaws.com" } }]
  })
}

resource "aws_cloudwatch_log_group" "backup" {
  for_each          = local.backup_handlers
  name              = "/aws/lambda/${local.backup_name}-${each.key}"
  retention_in_days = 14
}

resource "aws_iam_role_policy" "backup_lambda" {
  for_each = local.backup_handlers
  role     = aws_iam_role.backup_lambda[each.key].name
  name     = "runtime"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "${aws_cloudwatch_log_group.backup[each.key].arn}:*"
      }, {
      Effect   = "Allow"
      Action   = "ssm:GetParameter"
      Resource = each.key == "monitor" ? aws_ssm_parameter.backup_maintenance.arn : "${local.backup_base}${local.backup_slack}"
      }], each.key == "monitor" ? [{
      Effect    = "Allow"
      Action    = "s3:ListBucket"
      Resource  = module.k8s_backup_bucket.s3_bucket_arn
      Condition = { StringEquals = { "s3:prefix" = "scheduled/" } }
      }, {
      Effect    = "Allow"
      Action    = "cloudwatch:PutMetricData"
      Resource  = "*"
      Condition = { StringEquals = { "cloudwatch:namespace" = "BlogApp/Backup" } }
    }] : [])
  })
}

data "archive_file" "backup" {
  for_each         = local.backup_handlers
  type             = "zip"
  source_file      = "${path.module}/lambda/backup-monitor/${each.key}.py"
  output_path      = "${path.root}/.terraform/backup-${each.key}.zip"
  output_file_mode = "0644"
}

resource "aws_lambda_function" "backup" {
  for_each         = local.backup_handlers
  function_name    = "${local.backup_name}-${each.key}"
  role             = aws_iam_role.backup_lambda[each.key].arn
  runtime          = "python3.12"
  handler          = "${each.key}.handler"
  filename         = data.archive_file.backup[each.key].output_path
  source_code_hash = data.archive_file.backup[each.key].output_base64sha256
  timeout          = 45
  memory_size      = 128
  environment {
    variables = each.key == "monitor" ? {
      BACKUP_BUCKET     = local.k8s_backup_bucket_name
      BACKUP_ACCOUNT_ID = var.aws_account_id
      MAINTENANCE       = aws_ssm_parameter.backup_maintenance.name
      } : {
      TOPIC             = aws_sns_topic.backup.arn
      WEBHOOK_PARAMETER = local.backup_slack
    }
  }
  depends_on = [aws_iam_role_policy.backup_lambda]
}

resource "aws_lambda_permission" "backup_notify" {
  statement_id  = "BackupAlertsOnly"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.backup["notify"].function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.backup.arn
}

resource "aws_sns_topic_subscription" "backup" {
  topic_arn  = aws_sns_topic.backup.arn
  protocol   = "lambda"
  endpoint   = aws_lambda_function.backup["notify"].arn
  depends_on = [aws_lambda_permission.backup_notify]
}

resource "aws_iam_role" "backup_schedule" {
  name = "${local.backup_name}-scheduler"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "scheduler.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = { StringEquals = {
        "aws:SourceAccount" = var.aws_account_id
        "aws:SourceArn"     = "arn:aws:scheduler:${var.aws_region}:${var.aws_account_id}:schedule-group/default"
      } }
    }]
  })
}

resource "aws_iam_role_policy" "backup_schedule" {
  role = aws_iam_role.backup_schedule.name
  name = "invoke-monitor"
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "lambda:InvokeFunction", Resource = aws_lambda_function.backup["monitor"].arn }]
  })
}

resource "aws_scheduler_schedule" "backup" {
  name                = "${local.backup_name}-check"
  schedule_expression = "rate(15 minutes)"
  flexible_time_window { mode = "OFF" }
  target {
    arn      = aws_lambda_function.backup["monitor"].arn
    role_arn = aws_iam_role.backup_schedule.arn
    retry_policy {
      maximum_event_age_in_seconds = 600
      maximum_retry_attempts       = 2
    }
  }
  depends_on = [aws_iam_role_policy.backup_schedule]
}

resource "aws_cloudwatch_metric_alarm" "backup" {
  for_each            = local.backup_alarms
  alarm_name          = "${local.backup_name}-${each.key}"
  alarm_description   = each.value
  namespace           = "BlogApp/Backup"
  metric_name         = each.key
  dimensions          = { Environment = "dev" }
  statistic           = "Maximum"
  period              = 900
  evaluation_periods  = each.key == "BackupMonitorHeartbeat" ? 2 : 1
  threshold           = 1
  comparison_operator = each.key == "BackupMonitorHeartbeat" ? "LessThanThreshold" : "GreaterThanOrEqualToThreshold"
  treat_missing_data  = each.key == "BackupMonitorHeartbeat" ? "breaching" : "missing"
  alarm_actions       = [aws_sns_topic.backup.arn]
  ok_actions          = [aws_sns_topic.backup.arn]
  depends_on          = [aws_lambda_invocation.backup_initial, aws_scheduler_schedule.backup, aws_sns_topic_subscription.backup, aws_sns_topic_policy.backup]
}

resource "aws_cloudwatch_metric_alarm" "backup_errors" {
  for_each            = local.backup_handlers
  alarm_name          = "${local.backup_name}-${each.key}-errors"
  namespace           = "AWS/Lambda"
  metric_name         = "Errors"
  dimensions          = { FunctionName = aws_lambda_function.backup[each.key].function_name }
  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = each.key == "notify" ? [] : [aws_sns_topic.backup.arn]
  ok_actions          = each.key == "notify" ? [] : [aws_sns_topic.backup.arn]
}

resource "aws_lambda_invocation" "backup_initial" {
  function_name = aws_lambda_function.backup["monitor"].function_name
  input         = jsonencode({ source = "terraform" })
  triggers      = { code = data.archive_file.backup["monitor"].output_base64sha256 }
}
