terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
  }
  # Uncomment and configure for remote state
  # backend "s3" {
  #   bucket  = "my-terraform-state"
  #   key     = "security-baseline/terraform.tfstate"
  #   region  = "eu-west-2"
  #   encrypt = true
  # }
}

provider "aws" {
  region = var.aws_region
  # profile = "my-aws-profile"
}

# ── Pre-existing S3 bucket for Config and CloudTrail logs ──────────────────
# This example assumes the S3 bucket already exists.
# For production, create the bucket in a separate Terraform root with
# versioning, access logging, and the correct bucket policy for
# Config/CloudTrail delivery before applying this module.

module "security_baseline" {
  source = "../../"

  # Feature flags — enable all for a full baseline
  enable_securityhub    = true
  enable_guardduty      = true
  enable_config         = true
  enable_cloudtrail     = true
  enable_accessanalyzer = true

  # Security Hub
  securityhub_enable_cis_standard  = true
  securityhub_enable_fsbp_standard = true
  securityhub_enable_pci_standard  = false

  # GuardDuty — enable all protection plans
  guardduty_enable_s3_protection      = true
  guardduty_enable_eks_protection     = true
  guardduty_enable_malware_protection = true
  guardduty_enable_rds_protection     = true
  guardduty_enable_lambda_protection  = true

  # Config
  config_s3_bucket_name    = var.logs_bucket_name
  config_s3_key_prefix     = "config"
  config_enable_managed_rules = true

  # CloudTrail — multi-region, KMS-encrypted, streamed to CloudWatch Logs
  cloudtrail_s3_bucket_name            = var.logs_bucket_name
  cloudtrail_s3_key_prefix             = "cloudtrail"
  cloudtrail_is_multi_region_trail     = true
  cloudtrail_enable_cloudwatch_logs    = true
  cloudtrail_cloudwatch_logs_retention = 365
  # kms_key_arn = null  ← leave null to have the module create a new KMS key

  # IAM Access Analyzer
  accessanalyzer_analyzer_name = "account-analyzer"
  accessanalyzer_analyzer_type = "ACCOUNT"

  # Optional: SNS topic for GuardDuty high-severity finding alerts
  alert_sns_topic_arn = var.alert_sns_topic_arn

  tags = {
    Environment = var.environment
    Owner       = "security-team"
    CostCentre  = "security"
  }
}

# ── Outputs ────────────────────────────────────────────────────────────────
output "baseline_summary"       { value = module.security_baseline.baseline_summary }
output "guardduty_detector_id"  { value = module.security_baseline.guardduty_detector_id }
output "cloudtrail_trail_arn"   { value = module.security_baseline.cloudtrail_trail_arn }
output "cloudtrail_kms_key_arn" { value = module.security_baseline.cloudtrail_kms_key_arn }
output "securityhub_hub_arn"    { value = module.security_baseline.securityhub_hub_arn }
