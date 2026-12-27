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

data "azurerm_policy_definition_built_in" "require_tag" {
  display_name = "Require a tag on resources"
}

resource "azurerm_subscription_policy_assignment" "require_tag" {
  for_each = toset(local.required_tags)

  name                 = "require-tag-${each.key}"
  display_name         = "Require the ${each.key} tag on resources"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition_built_in.require_tag.id
  enforce              = true
  not_scopes           = local.tag_exempt_scopes

  parameters = jsonencode({
    tagName = {
      value = each.key
    }
  })
}

data "azurerm_policy_definition_built_in" "require_tag_rg" {
  display_name = "Require a tag on resource groups"
}

resource "azurerm_subscription_policy_assignment" "require_tag_rg" {
  for_each = toset(local.required_tags)

  name                 = "require-tag-rg-${each.key}"
  display_name         = "Require the ${each.key} tag on resource groups"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition_built_in.require_tag_rg.id
  enforce              = true
  not_scopes           = local.tag_exempt_scopes

  parameters = jsonencode({
    tagName = {
      value = each.key
    }
  })
}

