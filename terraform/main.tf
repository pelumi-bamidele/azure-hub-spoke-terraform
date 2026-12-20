module "hub" {
  source = "./modules/hub"

  name_suffix           = local.name_suffix
  location              = var.location
  tags                  = local.tags
  address_space         = ["10.100.0.0/22"]
  bastion_subnet_prefix = "10.100.0.0/26"
  shared_subnet_prefix  = "10.100.1.0/24"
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