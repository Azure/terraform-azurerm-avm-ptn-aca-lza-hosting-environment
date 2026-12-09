provider "azapi" {}

# Required by the existing AzureRM dependencies inside the module under test.
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  storage_use_azuread = true
}

module "aca_lza_hosting" {
  source = "../../"

  application_insights_enabled                    = true
  dapr_instrumentation_enabled                    = false
  location                                        = var.location
  spoke_infra_subnet_address_prefix               = "10.0.0.0/23"
  spoke_private_endpoints_subnet_address_prefix   = "10.0.2.0/24"
  spoke_vnet_address_prefixes                     = ["10.0.0.0/16"]
  enable_telemetry                                = var.enable_telemetry
  spoke_application_gateway_subnet_address_prefix = "10.0.3.0/24"

  # Test teardown cannot delete a workspace while replication is enabled.
  log_analytics_workspace_replication_enabled = false
}
