# ---------------------------------------------------------------------------
# Feature flags
# ---------------------------------------------------------------------------

variable "enable_securityhub" {
  description = "Enable AWS Security Hub with CIS and FSBP standards."
  type        = bool
  default     = true
}

variable "enable_guardduty" {
  description = "Enable Amazon GuardDuty threat detection."
  type        = bool
  default     = true
}

variable "enable_config" {
  description = "Enable AWS Config recorder and managed rules."
  type        = bool
  default     = true
}

variable "enable_cloudtrail" {
  description = "Enable multi-region CloudTrail with KMS encryption."
  type        = bool
  default     = true
}

variable "enable_accessanalyzer" {
  description = "Enable IAM Access Analyzer."
  type        = bool
  default     = true
}

# ---------------------------------------------------------------------------
# Security Hub
# ---------------------------------------------------------------------------

variable "securityhub_enable_cis_standard" {
  description = "Enable the CIS AWS Foundations Benchmark standard in Security Hub."
  type        = bool
  default     = true
}

variable "securityhub_enable_fsbp_standard" {
  description = "Enable the AWS Foundational Security Best Practices standard in Security Hub."
  type        = bool
  default     = true
}

variable "securityhub_enable_pci_standard" {
  description = "Enable the PCI DSS standard in Security Hub."
  type        = bool
  default     = false
}

variable "securityhub_auto_enable_controls" {
  description = "Automatically enable new Security Hub controls when they are added to an enabled standard."
  type        = bool
  default     = true
}

variable "securityhub_aggregation_region" {
  description = "If set, configure this region as the Security Hub aggregation region. Leave null to skip aggregation configuration."
  type        = string
  default     = null
}

# ---------------------------------------------------------------------------
# GuardDuty
# ---------------------------------------------------------------------------

variable "guardduty_enable_s3_protection" {
  description = "Enable GuardDuty S3 protection (monitors S3 data access events)."
  type        = bool
  default     = true
}

variable "guardduty_enable_eks_protection" {
  description = "Enable GuardDuty EKS audit log monitoring."
  type        = bool
  default     = true
}

variable "guardduty_enable_malware_protection" {
  description = "Enable GuardDuty malware protection for EC2 instances."
  type        = bool
  default     = true
}

variable "guardduty_enable_rds_protection" {
  description = "Enable GuardDuty RDS login activity monitoring."
  type        = bool
  default     = true
}

variable "guardduty_enable_lambda_protection" {
  description = "Enable GuardDuty Lambda network activity monitoring."
  type        = bool
  default     = true
}

variable "guardduty_finding_publishing_frequency" {
  description = "Frequency at which GuardDuty publishes findings. Valid values: FIFTEEN_MINUTES, ONE_HOUR, SIX_HOURS."
  type        = string
  default     = "SIX_HOURS"

  validation {
    condition     = contains(["FIFTEEN_MINUTES", "ONE_HOUR", "SIX_HOURS"], var.guardduty_finding_publishing_frequency)
    error_message = "Valid values: FIFTEEN_MINUTES, ONE_HOUR, SIX_HOURS."
  }
}

# ---------------------------------------------------------------------------
# AWS Config
# ---------------------------------------------------------------------------

variable "config_s3_bucket_name" {
  description = "S3 bucket name for AWS Config delivery. Must already exist or be created outside this module."
  type        = string
}

variable "config_s3_key_prefix" {
  description = "S3 key prefix for AWS Config delivery."
  type        = string
  default     = "config"
}

variable "config_delivery_frequency" {
  description = "Frequency for AWS Config configuration snapshots. Valid values: One_Hour, Three_Hours, Six_Hours, Twelve_Hours, TwentyFour_Hours."
  type        = string
  default     = "TwentyFour_Hours"
}

variable "config_enable_managed_rules" {
  description = "Deploy the managed Config rules defined in config_managed_rules."
  type        = bool
  default     = true
}

variable "config_managed_rules" {
  description = "Map of AWS Config managed rules to deploy. Key is a friendly name; value is the managed rule identifier and optional input parameters."
  type = map(object({
    source_identifier = string
    input_parameters  = optional(map(string), {})
    description       = optional(string, "")
  }))
  default = {
    root_mfa_enabled = {
      source_identifier = "ROOT_ACCOUNT_MFA_ENABLED"
      description       = "Checks whether the root user of your AWS account requires multi-factor authentication for console sign-in."
    }
    iam_password_policy = {
      source_identifier = "IAM_PASSWORD_POLICY"
      description       = "Checks whether the account password policy meets the specified requirements."
      input_parameters = {
        RequireUppercaseCharacters = "true"
        RequireLowercaseCharacters = "true"
        RequireSymbols             = "true"
        RequireNumbers             = "true"
        MinimumPasswordLength      = "14"
        PasswordReusePrevention    = "24"
        MaxPasswordAge             = "90"
      }
    }
    access_keys_rotated = {
      source_identifier = "ACCESS_KEYS_ROTATED"
      description       = "Checks whether the active access keys are rotated within the number of days specified in maxAccessKeyAge."
      input_parameters = {
        maxAccessKeyAge = "90"
      }
    }
    s3_bucket_public_read_prohibited = {
      source_identifier = "S3_BUCKET_PUBLIC_READ_PROHIBITED"
      description       = "Checks that your S3 buckets do not allow public read access."
    }
    s3_bucket_public_write_prohibited = {
      source_identifier = "S3_BUCKET_PUBLIC_WRITE_PROHIBITED"
      description       = "Checks that your S3 buckets do not allow public write access."
    }
    s3_bucket_server_side_encryption_enabled = {
      source_identifier = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED"
      description       = "Checks that your S3 bucket either has S3 default encryption enabled or that the S3 bucket policy explicitly denies put-object requests without server side encryption."
    }
    ebs_encryption_by_default = {
      source_identifier = "EC2_EBS_ENCRYPTION_BY_DEFAULT"
      description       = "Checks whether Amazon Elastic Block Store (Amazon EBS) encryption is enabled by default."
    }
    rds_storage_encrypted = {
      source_identifier = "RDS_STORAGE_ENCRYPTED"
      description       = "Checks whether storage encryption is enabled for your RDS DB instances."
    }
    cloudtrail_enabled = {
      source_identifier = "CLOUD_TRAIL_ENABLED"
      description       = "Checks whether AWS CloudTrail is enabled in your AWS account."
    }
    guardduty_enabled = {
      source_identifier = "GUARDDUTY_ENABLED_CENTRALIZED"
      description       = "Checks whether Amazon GuardDuty is enabled in your AWS account and region."
    }
    securityhub_enabled = {
      source_identifier = "SECURITYHUB_ENABLED"
      description       = "Checks whether Security Hub is enabled for an AWS account."
    }
  }
}

# ---------------------------------------------------------------------------
# CloudTrail
# ---------------------------------------------------------------------------

variable "cloudtrail_trail_name" {
  description = "Name for the CloudTrail trail."
  type        = string
  default     = "security-baseline-trail"
}

variable "cloudtrail_s3_bucket_name" {
  description = "S3 bucket name for CloudTrail log delivery. Must already exist or be created outside this module."
  type        = string
}

variable "cloudtrail_s3_key_prefix" {
  description = "S3 key prefix for CloudTrail log delivery."
  type        = string
  default     = "cloudtrail"
}

variable "cloudtrail_enable_log_file_validation" {
  description = "Enable CloudTrail log file integrity validation."
  type        = bool
  default     = true
}

variable "cloudtrail_include_global_service_events" {
  description = "Include global service events (e.g. IAM) in the trail."
  type        = bool
  default     = true
}

variable "cloudtrail_is_multi_region_trail" {
  description = "Apply the trail to all regions. Recommended: true."
  type        = bool
  default     = true
}

variable "cloudtrail_enable_cloudwatch_logs" {
  description = "Stream CloudTrail events to a CloudWatch Logs log group."
  type        = bool
  default     = true
}

variable "cloudtrail_cloudwatch_logs_retention" {
  description = "Retention period in days for the CloudTrail CloudWatch Logs group."
  type        = number
  default     = 365
}

variable "cloudtrail_kms_key_arn" {
  description = "ARN of a KMS key to use for encrypting CloudTrail logs. If null, a new key is created."
  type        = string
  default     = null
}

# ---------------------------------------------------------------------------
# IAM Access Analyzer
# ---------------------------------------------------------------------------

variable "accessanalyzer_analyzer_name" {
  description = "Name for the IAM Access Analyzer."
  type        = string
  default     = "security-baseline-analyzer"
}

variable "accessanalyzer_analyzer_type" {
  description = "Type of IAM Access Analyzer. ACCOUNT analyzes the current account; ORGANIZATION analyzes the entire AWS Organization (requires management account)."
  type        = string
  default     = "ACCOUNT"

  validation {
    condition     = contains(["ACCOUNT", "ORGANIZATION"], var.accessanalyzer_analyzer_type)
    error_message = "Valid values: ACCOUNT or ORGANIZATION."
  }
}

# ---------------------------------------------------------------------------
# Shared
# ---------------------------------------------------------------------------

variable "alert_sns_topic_arn" {
  description = "ARN of an SNS topic to receive GuardDuty finding alerts. Leave null to skip CloudWatch alarm creation."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags to apply to all resources created by this module."
  type        = map(string)
  default     = {}
}
