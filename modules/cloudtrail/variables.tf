variable "trail_name" {
  description = "Name for the CloudTrail trail."
  type        = string
  default     = "security-baseline-trail"
}

variable "s3_bucket_name" {
  description = "S3 bucket for CloudTrail log delivery."
  type        = string
}

variable "s3_key_prefix" {
  description = "S3 key prefix for CloudTrail delivery."
  type        = string
  default     = "cloudtrail"
}

variable "enable_log_file_validation" {
  description = "Enable log file integrity validation."
  type        = bool
  default     = true
}

variable "include_global_service_events" {
  description = "Include global service events (e.g. IAM)."
  type        = bool
  default     = true
}

variable "is_multi_region_trail" {
  description = "Apply trail to all regions."
  type        = bool
  default     = true
}

variable "enable_cloudwatch_logs" {
  description = "Stream CloudTrail to CloudWatch Logs."
  type        = bool
  default     = true
}

variable "cloudwatch_logs_retention" {
  description = "Retention period in days for the CloudWatch Logs group."
  type        = number
  default     = 365
}

variable "kms_key_arn" {
  description = "Existing KMS key ARN for CloudTrail encryption. If null, a key is created."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}

output "trail_arn"     { value = aws_cloudtrail.this.arn }
output "kms_key_arn"   { value = local.kms_key_arn }
output "log_group_arn" {
  value = var.enable_cloudwatch_logs ? aws_cloudwatch_log_group.cloudtrail[0].arn : null
}
