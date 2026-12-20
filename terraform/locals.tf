locals {
  project = "pcng"

  region_short_map = {
    uksouth = "uks"
    ukwest  = "ukw"
  }
  region_short = local.region_short_map[var.location]

  # Every name ends with this, e.g. vnet-hub-pcng-lab-uks
  name_suffix = "${local.project}-${var.environment}-${local.region_short}"

  tags = {
    project     = "azure-hub-spoke"
    environment = var.environment
    owner       = var.owner
    managed_by  = "terraform"
    cost_centre = "portfolio-lab"
  }
}