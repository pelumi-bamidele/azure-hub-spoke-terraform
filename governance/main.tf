data "azurerm_subscription" "current" {}

data "azurerm_policy_definition_built_in" "allowed_locations" {
  display_name = "Allowed locations"
}

resource "azurerm_subscription_policy_assignment" "allowed_locations" {
  name                 = "allowed-locations-uk"
  display_name         = "Allow only UK regions"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition_built_in.allowed_locations.id

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = local.allowed_regions
    }
  })
}

data "azurerm_policy_definition_built_in" "allowed_locations_rg" {
  display_name = "Allowed locations for resource groups"
}

resource "azurerm_subscription_policy_assignment" "allowed_locations_rg" {
  name                 = "allowed-locations-rg-uk"
  display_name         = "Allow resource groups only in UK regions"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition_built_in.allowed_locations_rg.id

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = local.allowed_regions
    }
  })
}