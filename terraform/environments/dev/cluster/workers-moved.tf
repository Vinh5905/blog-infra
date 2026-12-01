moved {
  from = module.workers
  to   = module.workers["ap-southeast-1a"]
}

moved {
  from = aws_cloudwatch_event_rule.worker_launch
  to   = aws_cloudwatch_event_rule.worker_launch["ap-southeast-1a"]
}

moved {
  from = aws_cloudwatch_event_target.worker_launch
  to   = aws_cloudwatch_event_target.worker_launch["ap-southeast-1a"]
}

moved {
  from = aws_ssm_document.worker_launch
  to   = aws_ssm_document.worker_launch["ap-southeast-1a"]
}

moved {
  from = aws_cloudwatch_event_rule.worker_launch_failure
  to   = aws_cloudwatch_event_rule.worker_launch_failure["ap-southeast-1a"]
}

moved {
  from = aws_cloudwatch_event_target.worker_launch_alerts
  to   = aws_cloudwatch_event_target.worker_launch_alerts["ap-southeast-1a"]
}

moved {
  from = aws_cloudwatch_metric_alarm.worker_launch_repeated_failures
  to   = aws_cloudwatch_metric_alarm.worker_launch_repeated_failures["ap-southeast-1a"]
}

moved {
  from = aws_ssm_document.worker_launch_pause
  to   = aws_ssm_document.worker_launch_pause["ap-southeast-1a"]
}

moved {
  from = aws_cloudwatch_event_rule.worker_launch_pause
  to   = aws_cloudwatch_event_rule.worker_launch_pause["ap-southeast-1a"]
}

moved {
  from = aws_cloudwatch_event_target.worker_launch_pause
  to   = aws_cloudwatch_event_target.worker_launch_pause["ap-southeast-1a"]
}

moved {
  from = aws_autoscaling_lifecycle_hook.worker_termination
  to   = aws_autoscaling_lifecycle_hook.worker_termination["ap-southeast-1a"]
}