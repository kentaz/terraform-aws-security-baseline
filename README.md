# terraform-aws-security-baseline

> Reusable Terraform module enabling a full AWS account security baseline in one apply.

[![TFLint](https://img.shields.io/badge/tflint-clean-success?logo=terraform&logoColor=white)](https://github.com/terraform-linters/tflint)
[![License](https://img.shields.io/badge/license-Apache_2.0-blue)](LICENSE)
[![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.5.0-623CE4?logo=terraform)](https://www.terraform.io/)
[![AWS Provider](https://img.shields.io/badge/aws_provider-%3E%3D5.0-FF9900?logo=amazonaws)](https://registry.terraform.io/providers/hashicorp/aws/latest)

Enables Security Hub (CIS + FSBP), GuardDuty with all protection plans,
AWS Config with a curated managed-rule set, multi-region CloudTrail with
KMS encryption, and IAM Access Analyzer — through a single module call
with sensible defaults.

Aligned to **ISO/IEC 27001:2022 Annex A controls** and **CIS AWS
Foundations Benchmark v1.4.0**. Each sub-module maps directly to one or
more ISO 27001 controls in the design notes below.

---

## Architecture

```
module "security_baseline"
│
├── modules/securityhub       Security Hub hub + CIS, FSBP, PCI standards
│                             → ISO 27001: A.8.8 (vulnerability mgmt)
│                               A.5.36 (compliance monitoring)
│
├── modules/guardduty         GuardDuty detector + all protection plans
│                             + CloudWatch alarm for high-severity findings
│                             → ISO 27001: A.8.16 (monitoring activities)
│                               A.5.25 (assessment and decision on IS events)
│
├── modules/config            Config recorder + delivery channel
│                             + 11 managed rules (IAM, S3, EBS, RDS, etc.)
│                             → ISO 27001: A.8.9 (configuration mgmt)
│                               A.5.36 (compliance with policies)
│
├── modules/cloudtrail        Multi-region trail + KMS key (auto-created)
│                             + CloudWatch Logs streaming
│                             → ISO 27001: A.8.15 (logging)
│                               A.8.17 (clock synchronisation)
│
└── modules/accessanalyzer    IAM Access Analyzer (ACCOUNT or ORGANIZATION)
                              → ISO 27001: A.8.2 (privileged access rights)
                                A.5.15 (access control)
```

---

## Quick start

```hcl
module "security_baseline" {
  source  = "github.com/kentaz/terraform-aws-security-baseline"

  config_s3_bucket_name     = "my-security-logs-bucket"
  cloudtrail_s3_bucket_name = "my-security-logs-bucket"

  tags = {
    Environment = "production"
    Owner       = "security-team"
  }
}
```

```bash
# Validate before applying
terraform init
terraform validate
terraform plan --dry-run   # review the plan

# Apply
terraform apply
```

The S3 bucket for Config and CloudTrail delivery must already exist with
the correct bucket policy before applying. See
[`docs/s3-bucket-policy.json`](docs/s3-bucket-policy.json) for the
required policy.

---

## What gets deployed

### Security Hub
- Enables Security Hub on the account
- Subscribes to CIS AWS Foundations Benchmark v1.4.0 (default: on)
- Subscribes to AWS Foundational Security Best Practices v1.0.0 (default: on)
- Subscribes to PCI DSS v3.2.1 (default: off)
- Optionally configures the account as a Security Hub aggregation region

### GuardDuty
- Enables GuardDuty detector with configurable finding publish frequency
- Enables S3 protection, EKS audit log monitoring, EC2 malware protection,
  RDS login activity monitoring, and Lambda network activity monitoring
  (all default: on)
- Optionally creates a CloudWatch alarm for high-severity findings routed
  to an SNS topic

### AWS Config
- Creates a Config configuration recorder (all supported resources,
  including global IAM resources)
- Creates a delivery channel to S3
- Creates an IAM role for Config with minimum required permissions
- Deploys 11 managed Config rules covering IAM, S3 encryption, EBS
  encryption, RDS encryption, CloudTrail, GuardDuty, and Security Hub

### CloudTrail
- Creates a multi-region trail (default: on)
- Enables log file integrity validation (default: on)
- Includes global service events — IAM (default: on)
- Records S3 data events for all buckets
- Creates a KMS key for log encryption (or accepts an existing key ARN)
- Enables key rotation on the created KMS key
- Streams events to a CloudWatch Logs log group (default: on, 365-day
  retention)

### IAM Access Analyzer
- Creates an analyzer scoped to ACCOUNT (default) or ORGANIZATION

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `enable_securityhub` | Enable Security Hub | `bool` | `true` | no |
| `enable_guardduty` | Enable GuardDuty | `bool` | `true` | no |
| `enable_config` | Enable AWS Config | `bool` | `true` | no |
| `enable_cloudtrail` | Enable CloudTrail | `bool` | `true` | no |
| `enable_accessanalyzer` | Enable IAM Access Analyzer | `bool` | `true` | no |
| `config_s3_bucket_name` | S3 bucket for Config delivery | `string` | — | yes |
| `cloudtrail_s3_bucket_name` | S3 bucket for CloudTrail delivery | `string` | — | yes |
| `cloudtrail_kms_key_arn` | KMS key ARN for CloudTrail. If null, a key is created | `string` | `null` | no |
| `alert_sns_topic_arn` | SNS topic ARN for GuardDuty alerts | `string` | `null` | no |
| `accessanalyzer_analyzer_type` | `ACCOUNT` or `ORGANIZATION` | `string` | `"ACCOUNT"` | no |
| `tags` | Additional tags for all resources | `map(string)` | `{}` | no |

See [`variables.tf`](variables.tf) for the full list including per-service tuning.

## Outputs

| Name | Description |
|------|-------------|
| `securityhub_hub_arn` | Security Hub hub ARN |
| `securityhub_enabled_standards` | List of enabled standard ARNs |
| `guardduty_detector_id` | GuardDuty detector ID |
| `guardduty_detector_arn` | GuardDuty detector ARN |
| `config_recorder_name` | Config recorder name |
| `cloudtrail_trail_arn` | CloudTrail trail ARN |
| `cloudtrail_kms_key_arn` | KMS key ARN used for CloudTrail encryption |
| `accessanalyzer_arn` | IAM Access Analyzer ARN |
| `baseline_summary` | Map of which components are enabled |

---

## ISO/IEC 27001:2022 control mapping

| Sub-module | ISO 27001 Annex A controls |
|-----------|--------------------------|
| Security Hub | A.5.36 Compliance with policies and standards · A.8.8 Management of technical vulnerabilities |
| GuardDuty | A.8.16 Monitoring activities · A.5.25 Assessment and decision on information security events |
| Config | A.8.9 Configuration management · A.5.36 Compliance with policies |
| CloudTrail | A.8.15 Logging · A.8.17 Clock synchronisation · A.5.28 Collection of evidence |
| IAM Access Analyzer | A.5.15 Access control · A.8.2 Privileged access rights |

---

## Pre-commit and linting

```bash
pip install pre-commit
pre-commit install
pre-commit run --all-files

# Terraform-specific
terraform fmt -recursive
terraform validate
tflint --recursive
```

---

## Design notes

**Why a sub-module per service?** Keeps the blast radius of changes small.
Disabling GuardDuty (e.g. in a sandbox environment) is a single flag —
no resources are created, no state is touched.

**Why does the module create the KMS key?** CloudTrail's KMS key policy
has non-obvious requirements (the `kms:EncryptionContext` condition,
the separate CloudWatch Logs decrypt statement). Creating and managing
the key inside the module ensures the policy is always correct. If you
have an existing KMS key, pass its ARN as `cloudtrail_kms_key_arn`.

**Why does Config create its own IAM role?** The alternative — using the
AWS-managed `AWSServiceRoleForConfig` — cannot be managed by Terraform
without importing it. An explicit role keeps the module self-contained and
auditable.

**Key rotation on CloudTrail KMS key** — enabled by default. This satisfies
CIS AWS Foundations Benchmark 3.7 and ISO 27001 A.8.24 (cryptographic controls).

---

## Roadmap

- **v1.1** — S3 bucket sub-module for creating the logging bucket with
  correct policy, versioning, and access logging
- **v1.2** — Multi-account deployment example using AWS Organizations
  delegated administrator pattern for Security Hub and GuardDuty
- **v1.3** — Security Hub custom actions and EventBridge rules for
  automated finding remediation

---

## Author

Kenneth Zendera — AWS Solutions Architect Professional · AWS Security Specialty ·
ISO/IEC 27001:2022 Lead Auditor · ISO/IEC 42001:2023 Lead Auditor

- GitHub: [@kentaz](https://github.com/kentaz)
- Site: [kenneth.zendera.co.za](https://kenneth.zendera.co.za)

## License

Apache License 2.0 — see [LICENSE](LICENSE).
