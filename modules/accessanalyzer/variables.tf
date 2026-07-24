variable "analyzer_name" {
  description = "Name for the IAM Access Analyzer."
  type        = string
  default     = "security-baseline-analyzer"
}

variable "analyzer_type" {
  description = "Analyzer type: ACCOUNT or ORGANIZATION."
  type        = string
  default     = "ACCOUNT"
}

variable "tags" {
  type    = map(string)
  default = {}
}

output "analyzer_arn"  { value = aws_accessanalyzer_analyzer.this.arn }
output "analyzer_name" { value = aws_accessanalyzer_analyzer.this.analyzer_name }
