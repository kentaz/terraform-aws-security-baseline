variable "enable_s3_protection" {
  description = "Enable GuardDuty S3 protection."
  type        = bool
  default     = true
}

variable "enable_eks_protection" {
  description = "Enable GuardDuty EKS audit log monitoring."
  type        = bool
  default     = true
}

variable "enable_malware_protection" {
  description = "Enable GuardDuty malware protection for EC2."
  type        = bool
  default     = true
}

variable "enable_rds_protection" {
  description = "Enable GuardDuty RDS login activity monitoring."
  type        = bool
  default     = true
}

variable "enable_lambda_protection" {
  description = "Enable GuardDuty Lambda network activity monitoring."
  type        = bool
  default     = true
}

variable "finding_publishing_frequency" {
  description = "GuardDuty finding publish frequency."
  type        = string
  default     = "SIX_HOURS"
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for high-severity finding alerts."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}

output "detector_id"  { value = aws_guardduty_detector.this.id }
output "detector_arn" { value = aws_guardduty_detector.this.arn }
