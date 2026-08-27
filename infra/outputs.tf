output "resource_group_name" {
  value = module.web_platform.resource_group_name
}

output "app_service_name" {
  value = module.web_platform.app_service_name
}

output "app_service_url" {
  value = module.web_platform.app_service_url
}

output "staging_slot_name" {
  value = module.web_platform.staging_slot_name
}

output "key_vault_name" {
  value = module.web_platform.key_vault_name
}

output "key_vault_uri" {
  value = module.web_platform.key_vault_uri
}

output "log_analytics_workspace_id" {
  value = module.web_platform.log_analytics_workspace_id
}

output "application_insights_connection_string" {
  value     = module.web_platform.application_insights_connection_string
  sensitive = true
}
