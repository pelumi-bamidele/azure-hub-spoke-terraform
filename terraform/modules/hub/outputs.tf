output "resource_group_name" {
  value = azurerm_resource_group.hub.name
}

output "vnet_id" {
  value = azurerm_virtual_network.hub.id
}

output "vnet_name" {
  value = azurerm_virtual_network.hub.name
}

output "bastion_subnet_id" {
  value = azurerm_subnet.bastion.id
}

output "shared_subnet_id" {
  value = azurerm_subnet.shared.id
}

output "bastion_subnet_prefix" {
  value = azurerm_subnet.bastion.address_prefixes[0]
}

output "resource_group_id" {
  value = azurerm_resource_group.hub.id
}