locals {
  vm_operations = {
    deallocate = "Microsoft.Compute/virtualMachines/deallocate/action"
    delete     = "Microsoft.Compute/virtualMachines/delete"
  }
}

resource "azurerm_monitor_metric_alert" "vm_cpu" {
  name                     = "alert-${var.prefix}-vm-cpu-high"
  resource_group_name      = var.resource_group_name
  scopes                   = var.vm_ids
  description              = "Average CPU above 80% for 15 minutes"
  severity                 = 2
  frequency                = "PT5M"
  window_size              = "PT15M"
  target_resource_type     = "Microsoft.Compute/virtualMachines"
  target_resource_location = var.vm_location
  tags                     = var.tags

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }
}

resource "azurerm_monitor_activity_log_alert" "vm" {
  for_each            = local.vm_operations
  name                = "alert-${var.prefix}-vm-${each.key}"
  resource_group_name = var.resource_group_name
  location            = "global"
  scopes              = [var.core_resource_group_id]
  description         = "A VM in the core resource group was ${each.key}d"
  tags                = var.tags

  criteria {
    category       = "Administrative"
    resource_type  = "Microsoft.Compute/virtualMachines"
    operation_name = each.value
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }
}




resource "azurerm_monitor_activity_log_alert" "vm_health" {
  name                = "alert-${var.prefix}-vm-health"
  resource_group_name = var.resource_group_name
  location            = "global"
  scopes              = [var.core_resource_group_id]
  description         = "Azure reports a resource in the core resource group as degraded or unavailable"
  tags                = var.tags

  criteria {
    category = "ResourceHealth"

    resource_health {
      current = ["Degraded", "Unavailable"]
    }
  }

  action {
    action_group_id = azurerm_monitor_action_group.this.id
  }
}