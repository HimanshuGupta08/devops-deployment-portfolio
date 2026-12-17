variable "name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "engine_version" {
  type    = string
  default = "17"
}

variable "instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "database_name" {
  type    = string
  default = "appdb"
}

variable "master_username" {
  type    = string
  default = "dbadmin"
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "backup_retention_period" {
  type    = number
  default = 7
}

variable "deletion_protection" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "monitoring_interval" {
  description = "Enhanced Monitoring interval in seconds"
  type        = number
  default     = 60

  validation {
    condition = contains(
      [0, 1, 5, 10, 15, 30, 60],
      var.monitoring_interval
    )
    error_message = "Invalid RDS monitoring interval."
  }
}

variable "performance_insights_enabled" {
  description = "Enable database performance monitoring"
  type        = bool
  default     = true
}

variable "parameter_group_family" {
  description = "PostgreSQL parameter group family"
  type        = string
  default     = "postgres17"
}

variable "log_statement" {
  description = "PostgreSQL statement logging level"
  type        = string
  default     = "ddl"
}

variable "log_min_duration_statement" {
  description = "Slow query logging threshold in milliseconds"
  type        = number
  default     = 1000
}

variable "performance_insights_kms_key_id" {
  description = "Customer-managed KMS key ARN for Performance Insights"
  type        = string
  default     = null
  nullable    = true
}
