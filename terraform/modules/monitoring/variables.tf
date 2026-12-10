variable "prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subscription_id" {
  type = string
}

variable "vm_ids" {
  type = list(string)
}

variable "vm_location" {
  type = string
}

variable "core_resource_group_id" {
  type = string
}

variable "alert_email" {
  type = string
}

variable "daily_quota_gb" {
  type    = number
  default = 0.5
}

variable "tags" {
  type = map(string)
}