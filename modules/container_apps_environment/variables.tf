variable "infrastructure_subnet_id" {
  type        = string
  description = "Subnet ID for ACA environment integration (delegated to Microsoft.App/environments)."
}

variable "location" {
  type        = string
  description = "Azure region for resources."
  nullable    = false
}

variable "log_analytics_workspace_customer_id" {
  type        = string
  description = "Customer ID (workspace ID) of the Log Analytics Workspace."
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Resource ID of an existing Log Analytics Workspace."
}

variable "name" {
  type        = string
  description = "Name of the Container Apps Managed Environment."
}

variable "resource_group_id" {
  type        = string
  description = "Resource group ID for the managed environment and DNS zone."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name for the managed environment and DNS zone."
}

variable "spoke_virtual_network_id" {
  type        = string
  description = "Spoke VNet resource ID to link to the private DNS zone."
}

variable "application_insights_enabled" {
  type        = bool
  default     = true
  description = "Whether to deploy Application Insights and link to LAW."
}

variable "container_apps_environment_storages" {
  type = map(object({
    access_mode  = string
    kind         = string
    share_name   = string
    account_name = string
    access_key   = string
  }))
  default     = {}
  description = "Additional storage mounts for the ACA environment. Keys are logical names."
  sensitive   = true
}

variable "container_registry_user_assigned_identity_id" {
  type        = string
  default     = null
  description = "Optional. Resource ID of the user-assigned identity used by ACA to pull from ACR. When null, no ACR pull identity is configured on the managed environment."
}

variable "dapr_instrumentation_enabled" {
  type        = bool
  default     = false
  description = "Enable Dapr instrumentation using Application Insights (requires application_insights_enabled)."
}

variable "enable_telemetry" {
  type        = bool
  default     = true
  description = <<DESCRIPTION
This variable controls whether or not telemetry is enabled for the module.
For more information see <https://aka.ms/avm/telemetryinfo>.
If it is set to false, then no telemetry will be collected.
DESCRIPTION
  nullable    = false
}

variable "hub_peering_enabled" {
  type        = bool
  default     = false
  description = "Whether hub peering is enabled. Used to determine if hub VNet link should be created."
  nullable    = false
}

variable "hub_virtual_network_id" {
  type        = string
  default     = null
  description = "Optional hub VNet resource ID to link to the private DNS zone. Required when hub_peering_enabled is true."
}

variable "tags" {
  type        = map(string)
  default     = null
  description = "Tags to apply to all resources."
}

variable "zone_redundant_resources_enabled" {
  type        = bool
  default     = true
  description = "If true, deploy zone-redundant resources (ACA env)."
}
