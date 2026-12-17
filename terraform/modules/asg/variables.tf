variable "name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "launch_template_id" {
  type = string
}

variable "launch_template_version" {
  type = number
}

variable "target_group_arns" {
  type = list(string)
}

variable "min_size" {
  type    = number
  default = 2
}

variable "desired_capacity" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 4
}

variable "cpu_target" {
  type    = number
  default = 60
}

variable "tags" {
  type    = map(string)
  default = {}
}
