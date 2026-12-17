variable "bucket_name" {
  description = "Centralized logging bucket name"
  type        = string
}

variable "artifact_bucket_id" {
  description = "Source artifact bucket ID"
  type        = string
}

variable "artifact_bucket_arn" {
  description = "Source artifact bucket ARN"
  type        = string
}

variable "vpc_id" {
  description = "VPC for flow logging"
  type        = string
}

variable "retention_days" {
  description = "Log retention in days"
  type        = number
  default     = 30
}

variable "tags" {
  type    = map(string)
  default = {}
}
