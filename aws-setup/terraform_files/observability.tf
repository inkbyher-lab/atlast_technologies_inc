resource "aws_sns_topic" "cloudwatch_alerts" {
  name = "cloudwatch-alerts"
}

resource "aws_sns_topic_subscription" "cloudwatch_alerts_email" {
  topic_arn = aws_sns_topic.cloudwatch_alerts.arn
  protocol  = "email"
  endpoint  = "munacopy@gmail.com"
}

resource "aws_cloudwatch_log_group" "ecs_state_change_logs" {
  name              = "/aws/ECS/container-logs"
  retention_in_days = 30
}
resource "aws_cloudwatch_metric_alarm" "db_cpu_utilization_alarm" {
  alarm_name          = "db-cpu-utilization-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  actions_enabled     = true
  alarm_actions       = [aws_sns_topic.cloudwatch_alerts.arn]

  dimensions = {
    dbinstanceidentifier = aws_db_instance.db_instance.id
  }
}

resource "aws_cloudwatch_metric_alarm" "ecs_cpu_utilization_alarm" {
  alarm_name          = "ecs-cpu-utilization-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  actions_enabled     = true
  alarm_actions       = [aws_sns_topic.cloudwatch_alerts.arn]

  dimensions = {
    ClusterName = aws_ecs_cluster.web_cluster.name
  }
}

resource "aws_cloudwatch_dashboard" "my_dashboard" {
  dashboard_name = "one-stop-dashboard"
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ClusterName", aws_ecs_cluster.web_cluster.name],
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", aws_db_instance.db_instance.id]
          ]
        }
      }
    ]
  })
}

resource "aws_cloudwatch_event_rule" "ecs_state_change_rule" {
  name        = "capture-ecs-state-changes"
  description = "Capture ECS state changes and log them to cloudwatch logs"
  event_pattern = jsonencode({
    detail-type = [
      "ECS Task State Change"
    ]
  })
}

resource "aws_cloudwatch_event_target" "ecs_state_change_target" {
  rule      = aws_cloudwatch_event_rule.ecs_state_change_rule.name
  target_id = "ecs-container-logs"
  arn       = aws_cloudwatch_log_group.ecs_state_change_logs.arn
}

# Todo: Add IAM access for cloudwatch to collect logs and metrics from ecs tasks.
# This will require creating an IAM role with the necessary permissions and attaching it to the ECS task definition.
#The IAM role should have policies that allow it to write logs to CloudWatch Logs and publish metrics to CloudWatch Metrics.
