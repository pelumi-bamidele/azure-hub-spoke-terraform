output "vm_id" {
  description = "Resource ID of the VM. The alert and backup will target this."
  value       = azurerm_linux_virtual_machine.this.id
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.this.name
}

output "private_ip_address" {
  value = azurerm_network_interface.this.private_ip_address
}

output "principal_id" {
  description = "Object ID of the VM's managed identity."
  value       = azurerm_linux_virtual_machine.this.identity[0].principal_id
}