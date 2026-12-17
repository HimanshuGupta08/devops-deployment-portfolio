variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "health_check_path" {
  type    = string
  default = "/nginx-health"
}

variable "app_port" {
  type    = number
  default = 80
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "certificate_arn" {
  description = "ARN of an issued ACM certificate"
  type        = string
  default     = null
  nullable    = true
}

variable "ssl_policy" {
  description = "TLS security policy for HTTPS listener"
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "enable_deletion_protection" {
  description = "Protect ALB from accidental deletion"
  type        = bool
  default     = true
}

variable "access_logs_bucket" {
  description = "S3 bucket for ALB access logs"
  type        = string
}

variable "access_logs_prefix" {
  description = "ALB access log prefix"
  type        = string
  default     = "alb"
}
