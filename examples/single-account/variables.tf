variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "eu-west-2"
}

variable "environment" {
  description = "Environment name tag value."
  type        = string
  default     = "production"
}

variable "logs_bucket_name" {
  description = "S3 bucket for Config and CloudTrail delivery (must already exist)."
  type        = string
}

variable "alert_sns_topic_arn" {
  description = "SNS topic ARN for GuardDuty high-severity alerts."
  type        = string
  default     = null
}
