output "application_gateway_id" {
  description = "The resource ID of the Application Gateway (when deployed)."
  value       = try(module.application_gateway[0].id, null)
}

output "application_gateway_public_ip" {
  description = "The public IP address of the Application Gateway (when deployed)."
  value       = try(module.application_gateway[0].public_ip_address, null)
}

output "application_insights_id" {
  description = "The resource ID of Application Insights (when enabled)."
  value       = module.container_apps_environment.application_insights_id
}

output "container_apps_environment_default_domain" {
  description = "The default domain of the Container Apps Managed Environment."
  value       = module.container_apps_environment.default_domain
}

output "container_apps_environment_id" {
  description = "The resource ID of the Container Apps Managed Environment."
  value       = module.container_apps_environment.managed_environment_id
}

output "container_apps_environment_private_dns_zone_id" {
  description = "The resource ID of the Private DNS Zone for the ACA environment default domain."
  value       = module.container_apps_environment.private_dns_zone_id
}

output "container_apps_environment_static_ip" {
  description = "The static IP address of the Container Apps Managed Environment."
  value       = module.container_apps_environment.static_ip_address
}

output "container_registry_id" {
  description = "The resource ID of the Azure Container Registry."
  value       = module.supporting_services.container_registry_id
}

output "container_registry_login_server" {
  description = "The name of the container registry login server."
  value       = module.supporting_services.container_registry_login_server
}

output "container_registry_name" {
  description = "The name of the Azure Container Registry."
  value       = module.supporting_services.container_registry_name
}

output "container_registry_user_assigned_identity_id" {
  description = "The resource ID of the user-assigned managed identity for ACR pulls."
  value       = module.supporting_services.container_registry_uai_id
}

output "container_registry_user_assigned_identity_principal_id" {
  description = "The principal ID of the user-assigned managed identity for ACR pulls. Grant this identity AcrPull on an existing registry when existing_container_registry_role_assignment_enabled is false."
  value       = module.supporting_services.container_registry_uai_principal_id
}

output "front_door_endpoint_hostname" {
  description = "The hostname of the Front Door endpoint (*.azurefd.net with Microsoft-managed certificate, when deployed)."
  value       = try(module.front_door[0].endpoint_hostname, null)
}

output "front_door_id" {
  description = "The resource ID of the Front Door profile (when deployed)."
  value       = try(module.front_door[0].id, null)
}

output "key_vault_id" {
  description = "The resource ID of the Azure Key Vault."
  value       = module.supporting_services.key_vault_id
}

output "key_vault_name" {
  description = "The name of the Azure Key Vault."
  value       = module.supporting_services.key_vault_name
}

output "linux_vm_id" {
  description = "The resource ID of the Linux jump box VM (when deployed)."
  value       = var.virtual_machine_jumpbox_os_type == "linux" ? module.vm_linux[0].vm_id : null
}

output "linux_vm_private_ip" {
  description = "The private IP address of the Linux jump box VM (when deployed)."
  value       = var.virtual_machine_jumpbox_os_type == "linux" ? module.vm_linux[0].vm_private_ip : null
}

output "log_analytics_workspace_id" {
  description = "The resource ID of the Azure Log Analytics Workspace"
  value       = module.spoke.log_analytics_workspace_id
}

output "log_analytics_workspace_name" {
  description = "The name of the Azure Log Analytics Workspace"
  value       = module.spoke.log_analytics_workspace_name
}

output "resource_group_name" {
  description = "The name of the resource group where resources are deployed."
  value       = local.resource_group_name
}

output "resource_id" {
  description = "The resource ID of the primary resource (resource group) deployed by this pattern module."
  value       = local.resource_group_id
}

output "resource_type_abbreviations" {
  description = "Resource type abbreviations used in naming"
  value       = module.naming.resource_type_abbreviations
}

output "resources_names" {
  description = "Computed resource names from naming module"
  value       = module.naming.resources_names
}

output "sample_app_fqdn" {
  description = "The FQDN of the sample Container App (when deployed)."
  value       = try(module.sample_application[0].fqdn, null)
}

output "sample_app_id" {
  description = "The resource ID of the sample Container App (when deployed)."
  value       = try(module.sample_application[0].id, null)
}

output "sample_app_name" {
  description = "The name of the sample Container App (when deployed)."
  value       = try(module.sample_application[0].name, null)
}

output "spoke_virtual_network_id" {
  description = "The resource ID of the spoke virtual network."
  value       = module.spoke.spoke_vnet_id
}

output "storage_account_name" {
  description = "The account name of the storage account."
  value       = module.supporting_services.storage_account_name
}

output "storage_account_resource_id" {
  description = "The resource ID of the storage account."
  value       = module.supporting_services.storage_account_id
}
