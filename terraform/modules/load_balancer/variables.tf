variable "prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "backend_nic_ids" {
  type = map(string)
}

variable "tags" {
  type = map(string)
}