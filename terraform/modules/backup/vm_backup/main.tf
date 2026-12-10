resource "azurerm_recovery_services_vault" "this_recovery" {
  name                = "rsv-${var.prefix}-backup"
  location            = var.location
  resource_group_name = var.resource_group_name

  sku               = "Standard"
  storage_mode_type = "LocallyRedundant"

  tags = var.tags
}

resource "azurerm_backup_policy_vm" "daily" {
  name                = "policy-${var.prefix}-daily"
  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.this_recovery.name

  timezone = "UTC"

  backup {
    frequency = "Daily"
    time      = "23:00"
  }

  retention_daily {
    count = 7
  }
}

resource "azurerm_backup_protected_vm" "this_protection" {
  for_each = var.vm_ids

  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.this_recovery.name

  source_vm_id     = each.value
  backup_policy_id = azurerm_backup_policy_vm.daily.id
}