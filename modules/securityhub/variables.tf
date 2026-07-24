variable "enable_cis_standard" {
  description = "Enable the CIS AWS Foundations Benchmark standard."
  type        = bool
  default     = true
}

variable "enable_fsbp_standard" {
  description = "Enable the AWS Foundational Security Best Practices standard."
  type        = bool
  default     = true
}

variable "enable_pci_standard" {
  description = "Enable the PCI DSS standard."
  type        = bool
  default     = false
}

variable "auto_enable_controls" {
  description = "Automatically enable new controls when added to an enabled standard."
  type        = bool
  default     = true
}

variable "aggregation_region" {
  description = "If set, configure this region as the Security Hub aggregation hub."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}

output "hub_arn" {
  value = aws_securityhub_account.this.id
}

output "enabled_standards" {
  value = compact([
    var.enable_cis_standard  ? try(aws_securityhub_standards_subscription.cis[0].id, null)  : null,
    var.enable_fsbp_standard ? try(aws_securityhub_standards_subscription.fsbp[0].id, null) : null,
    var.enable_pci_standard  ? try(aws_securityhub_standards_subscription.pci[0].id, null)  : null,
  ])
}
