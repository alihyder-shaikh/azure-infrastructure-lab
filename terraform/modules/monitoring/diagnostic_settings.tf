resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  name                       = "ds-${var.prefix}-activity-log"
  target_resource_id         = "/subscriptions/${var.subscription_id}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id

  dynamic "enabled_log" {
    for_each = ["Administrative", "Security", "ServiceHealth", "Alert", "Policy"]
    content {
      category = enabled_log.value
    }
  }
}