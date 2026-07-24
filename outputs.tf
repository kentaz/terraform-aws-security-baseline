output "securityhub_hub_arn" {
  description = "ARN of the Security Hub hub resource."
  value       = var.enable_securityhub ? module.securityhub[0].hub_arn : null
}

output "securityhub_enabled_standards" {
  description = "List of Security Hub standard ARNs that were enabled."
  value       = var.enable_securityhub ? module.securityhub[0].enabled_standards : []
}

output "guardduty_detector_id" {
  description = "ID of the GuardDuty detector."
  value       = var.enable_guardduty ? module.guardduty[0].detector_id : null
}

output "guardduty_detector_arn" {
  description = "ARN of the GuardDuty detector."
  value       = var.enable_guardduty ? module.guardduty[0].detector_arn : null
}

output "config_recorder_name" {
  description = "Name of the AWS Config configuration recorder."
  value       = var.enable_config ? module.config[0].recorder_name : null
}

output "config_delivery_channel_name" {
  description = "Name of the AWS Config delivery channel."
  value       = var.enable_config ? module.config[0].delivery_channel_name : null
}

output "cloudtrail_trail_arn" {
  description = "ARN of the CloudTrail trail."
  value       = var.enable_cloudtrail ? module.cloudtrail[0].trail_arn : null
}

output "cloudtrail_kms_key_arn" {
  description = "ARN of the KMS key used for CloudTrail log encryption."
  value       = var.enable_cloudtrail ? module.cloudtrail[0].kms_key_arn : null
}

output "accessanalyzer_arn" {
  description = "ARN of the IAM Access Analyzer."
  value       = var.enable_accessanalyzer ? module.accessanalyzer[0].analyzer_arn : null
}

output "baseline_summary" {
  description = "Summary of which baseline components are enabled."
  value = {
    securityhub    = var.enable_securityhub
    guardduty      = var.enable_guardduty
    config         = var.enable_config
    cloudtrail     = var.enable_cloudtrail
    accessanalyzer = var.enable_accessanalyzer
  }
}
