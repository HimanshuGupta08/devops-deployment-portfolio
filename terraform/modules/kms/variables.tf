variable "name" {
  description = "KMS key alias name"
  type        = string
}

variable "description" {
  description = "KMS key purpose"
  type        = string
}

variable "deletion_window_in_days" {
  type    = number
  default = 30
}

variable "tags" {
  type    = map(string)
  default = {}
}
