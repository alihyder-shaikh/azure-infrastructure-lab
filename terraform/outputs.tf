output "core_resource_group" { value = azurerm_resource_group.core.name }
output "ops_resource_group" { value = azurerm_resource_group.ops.name }
output "vnet_id" { value = module.network.vnet_id }
output "workload_subnet_id" { value = module.network.workload_subnet_id }


output "linux_vm_private_ip" {
  value = module.linux_vm.private_ip
}

output "windows_vm_private_ip" {
  value = module.windows_vm.private_ip
}



output "backup_vault_name" {
  value = module.vm_backup.vault_name
}

output "backup_vault_id" {
  value = module.vm_backup.vault_id
}

output "backup_policy_id" {
  value = module.vm_backup.backup_policy_id
}



output "storage_account_name" {
  value = module.blob_storage.storage_account_name
}

output "storage_container_name" {
  value = module.blob_storage.container_name
}

output "storage_blob_endpoint" {
  value = module.blob_storage.storage_account_primary_blob_endpoint
}


output "postgres_server_name" {
  value = module.database.server_name
}

output "postgres_fqdn" {
  value = module.database.fqdn
}

output "container_app_url" {
  value = "https://${module.container_workload.fqdn}"
}


output "lb_public_ip" {
  value = module.load_balancer.public_ip
}