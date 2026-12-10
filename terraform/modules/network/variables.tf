variable "prefix" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "vnet_cidr" { type = list(string) }
variable "workload_subnet_cidr" { type = list(string) }
variable "data_subnet_cidr" { type = list(string) }
variable "tags" { type = map(string) }

variable "lb_allowed_source" {
  type = string
}