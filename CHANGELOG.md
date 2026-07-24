# Changelog

All notable changes are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.0.0] — 2026-07

### Added
- Security Hub sub-module: CIS v1.4.0, FSBP, PCI standards + optional aggregation region
- GuardDuty sub-module: all protection plans (S3, EKS, malware, RDS, Lambda) + CloudWatch alarm for high-severity findings
- Config sub-module: recorder, delivery channel, IAM role, 11 curated managed rules
- CloudTrail sub-module: multi-region, log file validation, KMS key (auto-created with correct policy), CloudWatch Logs streaming
- IAM Access Analyzer sub-module: ACCOUNT and ORGANIZATION types
- ISO/IEC 27001:2022 Annex A control mapping in README
- Single-account example in examples/single-account/
- S3 bucket policy template for Config + CloudTrail delivery

[Unreleased]: https://github.com/kentaz/terraform-aws-security-baseline/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/kentaz/terraform-aws-security-baseline/releases/tag/v1.0.0
