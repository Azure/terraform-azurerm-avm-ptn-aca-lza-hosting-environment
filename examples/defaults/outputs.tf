output "application_gateway_id" {
  description = "The resource ID of the default Application Gateway."
  value       = module.aca_lza_hosting.application_gateway_id
}

output "container_apps_environment_id" {
  description = "The resource ID of the Container Apps managed environment."
  value       = module.aca_lza_hosting.container_apps_environment_id
}

output "resource_id" {
  description = "The resource ID of the resource group created by the module."
  value       = module.aca_lza_hosting.resource_id
}
