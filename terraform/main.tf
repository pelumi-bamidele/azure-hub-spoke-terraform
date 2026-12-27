module "hub" {
  source = "./modules/hub"

  name_suffix           = local.name_suffix
  location              = var.location
  tags                  = local.tags
  address_space         = ["10.100.0.0/22"]
  bastion_subnet_prefix = "10.100.0.0/26"
  shared_subnet_prefix  = "10.100.1.0/24"
  enable_bastion        = var.enable_bastion
  bastion_name          = "bas-hub-${local.name_suffix}"
}

module "spoke_app" {
  source = "./modules/spoke"

  spoke_name              = "app"
  name_suffix             = local.name_suffix
  location                = var.location
  tags                    = local.tags
  address_space           = ["10.100.4.0/22"]
  subnet_prefix           = "10.100.4.0/24"
  hub_vnet_id             = module.hub.vnet_id
  hub_vnet_name           = module.hub.vnet_name
  hub_resource_group_name = module.hub.resource_group_name
  bastion_subnet_prefix   = module.hub.bastion_subnet_prefix
}

module "spoke_data" {
  source = "./modules/spoke"

  spoke_name              = "data"
  name_suffix             = local.name_suffix
  location                = var.location
  tags                    = local.tags
  address_space           = ["10.100.8.0/22"]
  subnet_prefix           = "10.100.8.0/24"
  hub_vnet_id             = module.hub.vnet_id
  hub_vnet_name           = module.hub.vnet_name
  hub_resource_group_name = module.hub.resource_group_name
  bastion_subnet_prefix   = module.hub.bastion_subnet_prefix
}

module "compute_app" {
  source = "./modules/compute"

  vm_name              = "vm-app-${local.name_suffix}"
  location             = var.location
  resource_group_name  = module.spoke_app.resource_group_name
  subnet_id            = module.spoke_app.subnet_id
  admin_ssh_public_key = var.admin_ssh_public_key
  tags                 = local.tags
}

module "monitoring" {
  source = "./modules/monitoring"

  name                = "log-${local.name_suffix}"
  location            = var.location
  resource_group_name = module.hub.resource_group_name
  tags                = local.tags

  action_group_name = "ag-email-${local.name_suffix}"
  alert_email       = var.alert_email
  vm_id             = module.compute_app.vm_id
  vm_name           = module.compute_app.vm_name

  nsg_ids = {
    app  = module.spoke_app.nsg_id
    data = module.spoke_data.nsg_id
  }
}

module "backup" {
  source = "./modules/backup"

  name                = "rsv-${local.name_suffix}"
  location            = var.location
  resource_group_name = module.hub.resource_group_name
  vm_id               = module.compute_app.vm_id
  tags                = local.tags
}

# Network operators can manage networking in the hub, and nothing else
resource "azurerm_role_assignment" "network_operators" {
  scope                = module.hub.resource_group_id
  role_definition_name = "Network Contributor"
  principal_id         = var.network_operators_group_id
  principal_type       = "Group"
}

