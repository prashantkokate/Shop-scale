
resource "aws_sns_topic" "shopscale_alerts" {
  name = "shopscale-alerts"

  tags = {
    Name        = "shopscale-alerts"
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_sns_topic_subscription" "shopscale_email_alerts" {
  topic_arn = aws_sns_topic.shopscale_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}


resource "aws_cloudwatch_metric_alarm" "shopscale_ecs_cpu_high" {
  alarm_name          = "shopscale-ecs-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "ECS CPU utilization is above 80 percent"

  dimensions = {
    ClusterName = aws_ecs_cluster.shopscale_cluster.name
    ServiceName = aws_ecs_service.shopscale_backend.name
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
  ok_actions    = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_ecs_memory_high" {
  alarm_name          = "shopscale-ecs-memory-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "ECS memory utilization is above 80 percent"

  dimensions = {
    ClusterName = aws_ecs_cluster.shopscale_cluster.name
    ServiceName = aws_ecs_service.shopscale_backend.name
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
  ok_actions    = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_event_rule" "shopscale_deployment_failure" {
  name        = "shopscale-deployment-failure"
  description = "Detect failed ECS deployments"

  event_pattern = jsonencode({
    source        = ["aws.ecs"]
    "detail-type" = ["ECS Deployment State Change"]
    detail = {
      eventName = ["SERVICE_DEPLOYMENT_FAILED"]
    }
  })

  tags = {
    Project     = "ShopScale"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}


resource "aws_cloudwatch_event_target" "shopscale_failure_notification" {
  rule      = aws_cloudwatch_event_rule.shopscale_deployment_failure.name
  target_id = "shopscale-sns-alert"
  arn       = aws_sns_topic.shopscale_alerts.arn
}


resource "aws_sns_topic_policy" "shopscale_eventbridge_policy" {
  arn = aws_sns_topic.shopscale_alerts.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "AllowEventBridgePublish"
      Effect = "Allow"

      Principal = {
        Service = "events.amazonaws.com"
      }

      Action   = "sns:Publish"
      Resource = aws_sns_topic.shopscale_alerts.arn

      Condition = {
        ArnEquals = {
          "aws:SourceArn" = aws_cloudwatch_event_rule.shopscale_deployment_failure.arn
        }
      }
    }]
  })
}


resource "aws_cloudwatch_metric_alarm" "shopscale_alb_5xx" {
  alarm_name          = "shopscale-alb-5xx-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "HTTPCode_ELB_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 5
  alarm_description   = "ALB returned more than 5 server errors"

  dimensions = {
    LoadBalancer = aws_lb.shopscale_alb.arn_suffix
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_alb_request_count" {
  alarm_name          = "shopscale-alb-high-request-count"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "RequestCount"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 1000
  alarm_description   = "ALB received more than 1000 requests in 5 minutes"

  dimensions = {
    LoadBalancer = aws_lb.shopscale_alb.arn_suffix
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_rds_cpu_high" {
  alarm_name          = "shopscale-rds-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "RDS CPU utilization is above 80%"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.shopscale_postgres.identifier
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_rds_storage_low" {
  alarm_name          = "shopscale-rds-low-free-storage"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Minimum"
  threshold           = 2147483648
  alarm_description   = "RDS free storage is below 2 GB"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.shopscale_postgres.identifier
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_rds_connections_high" {
  alarm_name          = "shopscale-rds-high-connections"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Maximum"
  threshold           = 80
  alarm_description   = "RDS database connections exceeded 80"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.shopscale_postgres.identifier
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_backend_running_tasks_low" {
  alarm_name          = "shopscale-backend-running-tasks-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "RunningTaskCount"
  namespace           = "ECS/ContainerInsights"
  period              = 300
  statistic           = "Minimum"
  threshold           = 1
  alarm_description   = "ShopScale backend has fewer than one running task"

  dimensions = {
    ClusterName = aws_ecs_cluster.shopscale_cluster.name
    ServiceName = aws_ecs_service.shopscale_backend.name
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_frontend_running_tasks_low" {
  alarm_name          = "shopscale-frontend-running-tasks-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "RunningTaskCount"
  namespace           = "ECS/ContainerInsights"
  period              = 300
  statistic           = "Minimum"
  threshold           = 1
  alarm_description   = "ShopScale frontend has fewer than one running task"

  dimensions = {
    ClusterName = aws_ecs_cluster.shopscale_cluster.name
    ServiceName = aws_ecs_service.shopscale_frontend.name
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_log_metric_filter" "shopscale_backend_errors" {
  name           = "shopscale-backend-errors"
  log_group_name = aws_cloudwatch_log_group.shopscale_logs.name
  pattern        = "?ERROR ?Error ?error"

  metric_transformation {
    name      = "BackendErrorCount"
    namespace = "ShopScale/Application"
    value     = "1"
  }
}


resource "aws_cloudwatch_metric_alarm" "shopscale_backend_errors_high" {
  alarm_name          = "shopscale-backend-application-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "BackendErrorCount"
  namespace           = "ShopScale/Application"
  period              = 300
  statistic           = "Sum"
  threshold           = 5
  alarm_description   = "Backend application errors exceeded 5 in 5 minutes"

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_log_metric_filter" "shopscale_frontend_errors" {
  name           = "shopscale-frontend-errors"
  log_group_name = aws_cloudwatch_log_group.shopscale_logs.name
  pattern        = "?ERROR ?Error ?error"

  metric_transformation {
    name      = "FrontendErrorCount"
    namespace = "ShopScale/Application"
    value     = "1"
  }
}


resource "aws_cloudwatch_metric_alarm" "shopscale_frontend_errors_high" {
  alarm_name          = "shopscale-frontend-application-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "FrontendErrorCount"
  namespace           = "ShopScale/Application"
  period              = 300
  statistic           = "Sum"
  threshold           = 5
  alarm_description   = "Frontend application errors exceeded 5 in 5 minutes"

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_alb_latency_high" {
  alarm_name          = "shopscale-alb-high-response-time"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Average"
  threshold           = 2
  alarm_description   = "Average target response time exceeded 2 seconds"

  dimensions = {
    LoadBalancer = aws_lb.shopscale_alb.arn_suffix
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_rds_read_latency" {
  alarm_name          = "shopscale-rds-high-read-latency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "ReadLatency"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 0.05
  alarm_description   = "RDS average read latency exceeded 50 milliseconds"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.shopscale_postgres.identifier
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "shopscale_rds_write_latency" {
  alarm_name          = "shopscale-rds-high-write-latency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "WriteLatency"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 0.05
  alarm_description   = "RDS average write latency exceeded 50 milliseconds"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.shopscale_postgres.identifier
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "shopscale_unhealthy_hosts" {
  alarm_name          = "shopscale-alb-unhealthy-hosts"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "An ALB target is unhealthy"

  dimensions = {
    LoadBalancer = aws_lb.shopscale_alb.arn_suffix
    TargetGroup  = aws_lb_target_group.shopscale_frontend_tg.arn_suffix
  }

  alarm_actions = [aws_sns_topic.shopscale_alerts.arn]
}