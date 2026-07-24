data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# ---------------------------------------------------------------------------
# KMS key for CloudTrail encryption (created if no key ARN supplied)
# ---------------------------------------------------------------------------
resource "aws_kms_key" "cloudtrail" {
  count                   = var.kms_key_arn == null ? 1 : 0
  description             = "KMS key for CloudTrail log encryption — managed by terraform-aws-security-baseline"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.cloudtrail_kms[0].json
  tags                    = var.tags
}

resource "aws_kms_alias" "cloudtrail" {
  count         = var.kms_key_arn == null ? 1 : 0
  name          = "alias/cloudtrail-security-baseline"
  target_key_id = aws_kms_key.cloudtrail[0].key_id
}

data "aws_iam_policy_document" "cloudtrail_kms" {
  count = var.kms_key_arn == null ? 1 : 0

  # Root account full access
  statement {
    sid     = "RootFullAccess"
    effect  = "Allow"
    actions = ["kms:*"]
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
    resources = ["*"]
  }

  # CloudTrail encrypt
  statement {
    sid     = "CloudTrailEncrypt"
    effect  = "Allow"
    actions = ["kms:GenerateDataKey*"]
    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
    resources = ["*"]
    condition {
      test     = "StringLike"
      variable = "kms:EncryptionContext:aws:cloudtrail:arn"
      values   = ["arn:aws:cloudtrail:*:${data.aws_caller_identity.current.account_id}:trail/*"]
    }
  }

  # CloudTrail describe key
  statement {
    sid     = "CloudTrailDescribeKey"
    effect  = "Allow"
    actions = ["kms:DescribeKey"]
    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
    resources = ["*"]
  }

  # CloudWatch Logs decrypt (for log streaming)
  statement {
    sid    = "CloudWatchLogsDecrypt"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:ReEncryptFrom",
      "kms:GenerateDataKey",
      "kms:DescribeKey",
    ]
    principals {
      type        = "Service"
      identifiers = ["logs.${data.aws_region.current.name}.amazonaws.com"]
    }
    resources = ["*"]
    condition {
      test     = "ArnLike"
      variable = "kms:EncryptionContext:aws:logs:arn"
      values   = ["arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:*"]
    }
  }
}

locals {
  kms_key_arn = var.kms_key_arn != null ? var.kms_key_arn : aws_kms_key.cloudtrail[0].arn
}

# ---------------------------------------------------------------------------
# CloudWatch Logs log group
# ---------------------------------------------------------------------------
resource "aws_cloudwatch_log_group" "cloudtrail" {
  count             = var.enable_cloudwatch_logs ? 1 : 0
  name              = "/aws/cloudtrail/${var.trail_name}"
  retention_in_days = var.cloudwatch_logs_retention
  kms_key_id        = local.kms_key_arn
  tags              = var.tags
}

# IAM role for CloudTrail → CloudWatch Logs
data "aws_iam_policy_document" "cloudtrail_cw_assume" {
  count = var.enable_cloudwatch_logs ? 1 : 0
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cloudtrail_cw" {
  count              = var.enable_cloudwatch_logs ? 1 : 0
  name               = "cloudtrail-cloudwatch-${data.aws_region.current.name}"
  assume_role_policy = data.aws_iam_policy_document.cloudtrail_cw_assume[0].json
  tags               = var.tags
}

data "aws_iam_policy_document" "cloudtrail_cw_logs" {
  count = var.enable_cloudwatch_logs ? 1 : 0
  statement {
    effect    = "Allow"
    actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["${aws_cloudwatch_log_group.cloudtrail[0].arn}:*"]
  }
}

resource "aws_iam_role_policy" "cloudtrail_cw_logs" {
  count  = var.enable_cloudwatch_logs ? 1 : 0
  name   = "cloudtrail-cw-logs"
  role   = aws_iam_role.cloudtrail_cw[0].id
  policy = data.aws_iam_policy_document.cloudtrail_cw_logs[0].json
}

# ---------------------------------------------------------------------------
# CloudTrail trail
# ---------------------------------------------------------------------------
resource "aws_cloudtrail" "this" {
  name                          = var.trail_name
  s3_bucket_name                = var.s3_bucket_name
  s3_key_prefix                 = var.s3_key_prefix
  include_global_service_events = var.include_global_service_events
  is_multi_region_trail         = var.is_multi_region_trail
  enable_log_file_validation    = var.enable_log_file_validation
  kms_key_id                    = local.kms_key_arn

  cloud_watch_logs_group_arn = var.enable_cloudwatch_logs ? "${aws_cloudwatch_log_group.cloudtrail[0].arn}:*" : null
  cloud_watch_logs_role_arn  = var.enable_cloudwatch_logs ? aws_iam_role.cloudtrail_cw[0].arn : null

  event_selector {
    read_write_type           = "All"
    include_management_events = true

    data_resource {
      type   = "AWS::S3::Object"
      values = ["arn:aws:s3:::"]
    }
  }

  tags = var.tags
}
