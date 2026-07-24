variable "s3_bucket_name" {
  description = "S3 bucket for Config delivery."
  type        = string
}

variable "s3_key_prefix" {
  description = "S3 key prefix for Config delivery."
  type        = string
  default     = "config"
}

variable "delivery_frequency" {
  description = "Config snapshot delivery frequency."
  type        = string
  default     = "TwentyFour_Hours"
}

variable "enable_managed_rules" {
  description = "Deploy the curated set of managed Config rules."
  type        = bool
  default     = true
}

variable "managed_rules" {
  description = "Map of managed Config rules to deploy."
  type = map(object({
    source_identifier = string
    input_parameters  = optional(map(string), {})
    description       = optional(string, "")
  }))
  default = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}

output "recorder_name"         { value = aws_config_configuration_recorder.this.name }
output "delivery_channel_name" { value = aws_config_delivery_channel.this.name }
output "config_role_arn"       { value = aws_iam_role.config.arn }
