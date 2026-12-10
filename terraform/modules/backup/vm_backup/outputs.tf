output "vault_id" {
  value = azurerm_recovery_services_vault.this_recovery.id
}

output "vault_name" {
  value = azurerm_recovery_services_vault.this_recovery.name
}

output "backup_policy_id" {
  value = azurerm_backup_policy_vm.daily.id
}

output "protected_vm_ids" {
  value = {
    for key, vm in azurerm_backup_protected_vm.this_protection :
    key => vm.id
  }
}