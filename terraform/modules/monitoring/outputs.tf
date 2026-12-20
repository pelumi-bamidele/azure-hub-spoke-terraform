output "workspace_id" {
  description = "Resource ID of the workspace. Later steps point agents and alerts at it."
  value       = azurerm_log_analytics_workspace.this.id
}

output "workspace_name" {
  value = azurerm_log_analytics_workspace.this.name
}