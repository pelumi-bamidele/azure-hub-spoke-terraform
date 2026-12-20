output "resource_group_name" {
  value = azurerm_resource_group.spoke.name
}

output "vnet_id" {
  value = azurerm_virtual_network.spoke.id
}

output "vnet_name" {
  value = azurerm_virtual_network.spoke.name
}

output "subnet_id" {
  value = azurerm_subnet.workload.id
}

output "nsg_id" {
  value = azurerm_network_security_group.spoke.id
}