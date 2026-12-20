output "vault_name" {
  description = "Name of the Recovery Services vault."
  value       = azurerm_recovery_services_vault.this.name
}

output "policy_id" {
  description = "Resource ID of the daily VM backup policy."
  value       = azurerm_backup_policy_vm.daily.id
}