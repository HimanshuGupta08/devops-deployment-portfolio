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
