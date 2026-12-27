locals {
  allowed_regions = ["uksouth", "ukwest"]
  required_tags   = ["owner", "environment"]

  # Azure creates these itself and doesn't add our tags
  azure_managed_groups = ["NetworkWatcherRG", "AzureBackupRG_uksouth_1"]

  tag_exempt_scopes = [
    for name in local.azure_managed_groups :
    "${data.azurerm_subscription.current.id}/resourceGroups/${name}"
  ]
}