resource "aws_cloudwatch_event_rule" "worker_launch_failure" {
  for_each = local.worker_pools

  name        = "blogapp-dev-worker-launch-failure${each.value.suffix}"
  description = "Match failed or timed-out dev worker launch executions"
  state       = "ENABLED"

  event_pattern = jsonencode({
    source        = ["aws.ssm"]
    "detail-type" = ["EC2 Automation Execution Status-change Notification"]
    account       = [var.aws_account_id]
    region        = [var.aws_region]

    detail = {
      Definition = [
        aws_ssm_document.worker_launch[each.key].name
      ]

      Status = ["Failed", "TimedOut"]
    }
  })
}

resource "aws_sns_topic" "worker_launch_alerts" {
  name = "blogapp-dev-worker-launch-alerts"
}

data "aws_iam_policy_document" "worker_launch_alerts_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"

      values = [
        for rule in aws_cloudwatch_event_rule.worker_launch_failure :
        rule.arn
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [var.aws_account_id]
    }
  }
}

resource "aws_iam_role" "worker_launch_alerts" {
  name               = "blogapp-dev-worker-launch-alerts-publisher"
  assume_role_policy = data.aws_iam_policy_document.worker_launch_alerts_assume_role.json
}

data "aws_iam_policy_document" "worker_launch_alerts_publish" {
  statement {
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.worker_launch_alerts.arn]
  }
}

resource "aws_iam_role_policy" "worker_launch_alerts_publish" {
  name   = "blogapp-dev-worker-launch-alerts-publish"
  role   = aws_iam_role.worker_launch_alerts.name
  policy = data.aws_iam_policy_document.worker_launch_alerts_publish.json
}

resource "aws_cloudwatch_event_target" "worker_launch_alerts" {
  for_each = local.worker_pools

  rule      = aws_cloudwatch_event_rule.worker_launch_failure[each.key].name
  target_id = "PublishWorkerLaunchAlert"
  arn       = aws_sns_topic.worker_launch_alerts.arn
  role_arn  = aws_iam_role.worker_launch_alerts.arn

  input_transformer {
    input_paths = {
      runbook     = "$.detail.Definition"
      status      = "$.detail.Status"
      executionId = "$.detail.ExecutionId"
    }

    input_template = <<-JSON
      {
        "Runbook": <runbook>,
        "Status": <status>,
        "ExecutionId": <executionId>
      }
    JSON
  }

  depends_on = [
    aws_iam_role_policy.worker_launch_alerts_publish
  ]
}

resource "aws_cloudwatch_metric_alarm" "worker_launch_repeated_failures" {
  for_each = local.worker_pools

  alarm_name        = "blogapp-dev-worker-launch-repeated-failures${each.value.suffix}"
  alarm_description = "At least 3 dev worker launch failure events in 15 minutes"

  namespace   = "AWS/Events"
  metric_name = "MatchedEvents"
  statistic   = "Sum"

  dimensions = {
    RuleName = aws_cloudwatch_event_rule.worker_launch_failure[each.key].name
  }

  period              = 900
  evaluation_periods  = 1
  threshold           = 3
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "notBreaching"
}