module "hub" {
  source = "./modules/hub"

  name_suffix           = local.name_suffix
  location              = var.location
  tags                  = local.tags
  address_space         = ["10.100.0.0/22"]
  bastion_subnet_prefix = "10.100.0.0/26"
  shared_subnet_prefix  = "10.100.1.0/24"
}