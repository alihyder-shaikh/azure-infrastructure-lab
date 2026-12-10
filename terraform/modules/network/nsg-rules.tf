locals {
  workload_rules = {
    allow-web-from-vnet   = { priority = 100, ports = ["80", "443"], source = "VirtualNetwork" }
    allow-admin-from-vnet = { priority = 110, ports = ["22", "3389"], source = "VirtualNetwork" }
    # Bastion Developer reaches VMs from the Azure platform address
    allow-admin-from-bastion-dev = { priority = 120, ports = ["22", "3389"], source = "168.63.129.16" }
    allow-web-from-client        = { priority = 105, ports = ["80"], source = var.lb_allowed_source }
  }
}

resource "azurerm_network_security_rule" "workload" {
  for_each                    = local.workload_rules
  name                        = each.key
  priority                    = each.value.priority
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_ranges     = each.value.ports
  source_address_prefix       = each.value.source
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.workload.name
}


