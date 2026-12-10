resource "azurerm_resource_group" "core" {
  name     = "rg-${local.prefix}-core"
  location = var.location
  tags     = local.tags
}

resource "azurerm_resource_group" "ops" {
  name     = "rg-${local.prefix}-ops"
  location = var.location
  tags     = local.tags
}

module "network" {
  source               = "./modules/network"
  prefix               = local.prefix
  location             = var.location
  resource_group_name  = azurerm_resource_group.core.name
  vnet_cidr            = var.vnet_cidr
  workload_subnet_cidr = var.workload_subnet_cidr
  data_subnet_cidr     = var.data_subnet_cidr
  lb_allowed_source    = var.lb_allowed_source
  tags                 = local.tags

}

module "bastion" {
  source              = "./modules/bastion"
  prefix              = local.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  vnet_id             = module.network.vnet_id
  tags                = local.tags

  depends_on = [module.network]
}



module "linux_vm" {
  source              = "./modules/compute/linux_vm"
  name                = "vm-lin-${local.prefix}"
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  subnet_id           = module.network.workload_subnet_id
  vm_size             = var.linux_vm_size
  admin_username      = var.admin_username
  ssh_public_key      = file(pathexpand(var.ssh_public_key_path))
  tags                = local.tags
}

module "windows_vm" {
  source              = "./modules/compute/windows_vm"
  name                = "vm-win-${local.prefix}"
  computer_name       = substr("win${var.project}${var.environment}", 0, 15)
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  subnet_id           = module.network.workload_subnet_id
  vm_size             = var.windows_vm_size
  admin_username      = var.admin_username
  admin_password      = var.windows_admin_password
  tags                = local.tags
}


module "monitoring" {
  source                 = "./modules/monitoring"
  prefix                 = local.prefix
  location               = var.location
  resource_group_name    = azurerm_resource_group.ops.name
  subscription_id        = var.subscription_id
  vm_ids                 = [module.linux_vm.id, module.windows_vm.id]
  vm_location            = var.location
  core_resource_group_id = azurerm_resource_group.core.id
  alert_email            = var.alert_email
  tags                   = local.tags
}



module "vm_backup" {
  source = "./modules/backup/vm_backup"

  prefix              = local.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.ops.name

  vm_ids = {
    linux   = module.linux_vm.id
    windows = module.windows_vm.id
  }

  tags = local.tags
}




module "blob_storage" {
  source = "./modules/storage/blob_storage"

  storage_account_name = "st${replace(local.prefix, "-", "")}${substr(sha1(var.subscription_id), 0, 8)}"

  resource_group_name = azurerm_resource_group.ops.name
  location            = var.location

  linux_vm_principal_id   = module.linux_vm.principal_id
  windows_vm_principal_id = module.windows_vm.principal_id

  tags = local.tags
}



module "cost_management" {
  source          = "./modules/cost_management"
  prefix          = local.prefix
  subscription_id = var.subscription_id
  alert_email     = var.alert_email
}



module "database" {
  source              = "./modules/database"
  prefix              = local.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  subscription_id     = var.subscription_id
  vnet_id             = module.network.vnet_id
  subnet_id           = module.network.data_subnet_id
  admin_password      = var.postgres_admin_password
  tags                = local.tags
}


module "container_workload" {
  source                     = "./modules/container_workload"
  prefix                     = local.prefix
  location                   = var.location
  resource_group_name        = azurerm_resource_group.core.name
  log_analytics_workspace_id = module.monitoring.workspace_id
  tags                       = local.tags
}



module "load_balancer" {
  source              = "./modules/load_balancer"
  prefix              = local.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  tags                = local.tags

  backend_nic_ids = {
    linux   = module.linux_vm.nic_id
    windows = module.windows_vm.nic_id
  }
}