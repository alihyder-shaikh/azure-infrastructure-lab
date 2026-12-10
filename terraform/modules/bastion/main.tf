resource "azurerm_bastion_host" "this" {
  name                = "bas-${var.prefix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Developer"
  virtual_network_id  = var.vnet_id
  tags                = var.tags
}