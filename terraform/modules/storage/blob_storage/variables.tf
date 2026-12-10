variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the Storage Account"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
}

variable "linux_vm_principal_id" {
  description = "System-assigned managed identity principal ID of Linux VM"
  type        = string
}

variable "windows_vm_principal_id" {
  description = "System-assigned managed identity principal ID of Windows VM"
  type        = string
}