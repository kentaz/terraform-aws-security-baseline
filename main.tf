terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
  }
}

# ---------------------------------------------------------------------------
# Security Hub
# ---------------------------------------------------------------------------
module "securityhub" {
  count  = var.enable_securityhub ? 1 : 0
  source = "./modules/securityhub"

  enable_cis_standard          = var.securityhub_enable_cis_standard
  enable_fsbp_standard         = var.securityhub_enable_fsbp_standard
  enable_pci_standard          = var.securityhub_enable_pci_standard
  auto_enable_controls         = var.securityhub_auto_enable_controls
  aggregation_region           = var.securityhub_aggregation_region
  tags                         = local.merged_tags
}

# ---------------------------------------------------------------------------
# GuardDuty
# ---------------------------------------------------------------------------
module "guardduty" {
  count  = var.enable_guardduty ? 1 : 0
  source = "./modules/guardduty"

  enable_s3_protection         = var.guardduty_enable_s3_protection
  enable_eks_protection        = var.guardduty_enable_eks_protection
  enable_malware_protection    = var.guardduty_enable_malware_protection
  enable_rds_protection        = var.guardduty_enable_rds_protection
  enable_lambda_protection     = var.guardduty_enable_lambda_protection
  finding_publishing_frequency = var.guardduty_finding_publishing_frequency
  sns_topic_arn                = var.alert_sns_topic_arn
  tags                         = local.merged_tags
}

# ---------------------------------------------------------------------------
# AWS Config
# ---------------------------------------------------------------------------
module "config" {
  count  = var.enable_config ? 1 : 0
  source = "./modules/config"

  s3_bucket_name               = var.config_s3_bucket_name
  s3_key_prefix                = var.config_s3_key_prefix
  delivery_frequency           = var.config_delivery_frequency
  enable_managed_rules         = var.config_enable_managed_rules
  managed_rules                = var.config_managed_rules
  tags                         = local.merged_tags
}

# ---------------------------------------------------------------------------
# CloudTrail (multi-region, KMS-encrypted)
# ---------------------------------------------------------------------------
module "cloudtrail" {
  count  = var.enable_cloudtrail ? 1 : 0
  source = "./modules/cloudtrail"

  trail_name                   = var.cloudtrail_trail_name
  s3_bucket_name               = var.cloudtrail_s3_bucket_name
  s3_key_prefix                = var.cloudtrail_s3_key_prefix
  enable_log_file_validation   = var.cloudtrail_enable_log_file_validation
  include_global_service_events= var.cloudtrail_include_global_service_events
  is_multi_region_trail        = var.cloudtrail_is_multi_region_trail
  enable_cloudwatch_logs       = var.cloudtrail_enable_cloudwatch_logs
  cloudwatch_logs_retention    = var.cloudtrail_cloudwatch_logs_retention
  kms_key_arn                  = var.cloudtrail_kms_key_arn
  tags                         = local.merged_tags
}

# ---------------------------------------------------------------------------
# IAM Access Analyzer
# ---------------------------------------------------------------------------
module "accessanalyzer" {
  count  = var.enable_accessanalyzer ? 1 : 0
  source = "./modules/accessanalyzer"

  analyzer_name                = var.accessanalyzer_analyzer_name
  analyzer_type                = var.accessanalyzer_analyzer_type
  tags                         = local.merged_tags
}

# ---------------------------------------------------------------------------
# Locals
# ---------------------------------------------------------------------------
locals {
  merged_tags = merge(
    {
      ManagedBy = "terraform-aws-security-baseline"
      Module    = "security-baseline"
    },
    var.tags
  )
}
