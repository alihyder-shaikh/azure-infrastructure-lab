variable "prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "image" {
  type    = string
  default = "nginx:1.27-alpine"
}

variable "tags" {
  type = map(string)
}