variable "subscription_id" {
  type = string
}

variable "location" {
  type = string
}

variable "owner" {
  type = string
}

variable "project" {
  type    = string
  default = "portal"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "vnet_cidr" {
  type    = list(string)
  default = ["10.10.0.0/16"]
}

variable "workload_subnet_cidr" {
  type    = list(string)
  default = ["10.10.1.0/24"]
}

variable "data_subnet_cidr" {
  type    = list(string)
  default = ["10.10.2.0/24"]
}


variable "admin_username" {
  type    = string
  default = "azureadmin"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/portal_lab.pub"
}

variable "windows_admin_password" {
  type      = string
  sensitive = true
}

variable "linux_vm_size" {
  type    = string
  default = "Standard_B1s"
}

variable "windows_vm_size" {
  type    = string
  default = "Standard_B2s"
}



variable "alert_email" {
  type = string
}


variable "postgres_admin_password" {
  type      = string
  sensitive = true
}


variable "lb_allowed_source" {
  type = string
}