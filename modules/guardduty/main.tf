resource "aws_guardduty_detector" "this" {
  enable                       = true
  finding_publishing_frequency = var.finding_publishing_frequency

  datasources {
    s3_logs {
      enable = var.enable_s3_protection
    }
    kubernetes {
      audit_logs {
        enable = var.enable_eks_protection
      }
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = var.enable_malware_protection
        }
      }
    }
  }

  tags = var.tags
}

# RDS protection (separate resource — added in provider >= 5.x)
resource "aws_guardduty_detector_feature" "rds_login_events" {
  count       = var.enable_rds_protection ? 1 : 0
  detector_id = aws_guardduty_detector.this.id
  name        = "RDS_LOGIN_EVENTS"
  status      = "ENABLED"
}

# Lambda network activity monitoring
resource "aws_guardduty_detector_feature" "lambda_network_logs" {
  count       = var.enable_lambda_protection ? 1 : 0
  detector_id = aws_guardduty_detector.this.id
  name        = "LAMBDA_NETWORK_LOGS"
  status      = "ENABLED"
}

# CloudWatch alarm for high-severity findings
resource "aws_cloudwatch_metric_alarm" "guardduty_high_severity" {
  count               = var.sns_topic_arn != null ? 1 : 0
  alarm_name          = "guardduty-high-severity-findings"
  alarm_description   = "GuardDuty findings with severity >= 7 (High)"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  metric_name         = "FindingCount"
  namespace           = "AWS/GuardDuty"
  period              = 300
  statistic           = "Sum"
  threshold           = 1
  treat_missing_data  = "notBreaching"

  dimensions = {
    DetectorId = aws_guardduty_detector.this.id
    Severity   = "High"
  }

  alarm_actions = [var.sns_topic_arn]
  ok_actions    = [var.sns_topic_arn]

  tags = var.tags
}
