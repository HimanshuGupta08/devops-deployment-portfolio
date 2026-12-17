variable "bucket_name" {
  type = string
}

variable "noncurrent_version_retention_days" {
  type    = number
  default = 30
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "kms_key_arn" {
  description = "KMS key ARN for artifact encryption"
  type        = string
}
