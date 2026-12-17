variable "name" {
  description = "WAF Web ACL name"
  type        = string
}

variable "alb_arn" {
  description = "Application Load Balancer ARN"
  type        = string
}

variable "count_mode" {
  description = "Monitor managed rules without blocking"
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
