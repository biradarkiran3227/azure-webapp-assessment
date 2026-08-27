output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "app_service_name" {
  value = azurerm_linux_web_app.this.name
}

output "app_service_url" {
  value = "https://${azurerm_linux_web_app.this.default_hostname}"
}

output "staging_slot_name" {
  value = var.enable_production_slot ? azurerm_linux_web_app_slot.staging[0].name : null
}

output "key_vault_name" {
  value = azurerm_key_vault.this.name
}

output "key_vault_uri" {
  value = azurerm_key_vault.this.vault_uri
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.this.id
}

output "application_insights_connection_string" {
  value     = azurerm_application_insights.this.connection_string
  sensitive = true
}
