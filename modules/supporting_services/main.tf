###############################################
# Supporting Services - Inlined Resources     #
# (ACR, Key Vault, Storage Account)           #
###############################################

locals {
  # DNS Zone names
  acr_dns_zone_name = "privatelink.azurecr.io"
  # VNet links for ACR DNS zone
  acr_vnet_links_map = merge(
    {
      spoke = {
        name                 = "acr-spoke-link"
        virtual_network_id   = var.spoke_vnet_resource_id
        registration_enabled = false
      }
    },
    var.hub_peering_enabled ? {
      hub = {
        name                 = "acr-hub-link"
        virtual_network_id   = var.hub_vnet_resource_id
        registration_enabled = false
      }
    } : {}
  )
  # Azure CLI's first-party app ID (used when a user logs in interactively)
  azure_cli_client_id = "04b07795-8ddb-461a-bbee-02f9e1bf7b46"
  kv_dns_zone_name    = "privatelink.vaultcore.azure.net"
  # VNet links for Key Vault DNS zone
  kv_vnet_links_map = merge(
    {
      spoke = {
        name                 = "kv-spoke-link"
        virtual_network_id   = var.spoke_vnet_resource_id
        registration_enabled = false
      }
    },
    var.hub_peering_enabled ? {
      hub = {
        name                 = "kv-hub-link"
        virtual_network_id   = var.hub_vnet_resource_id
        registration_enabled = false
      }
    } : {}
  )
  # Determine principal type for Key Vault RBAC
  principal_type = (
    trimspace(data.azurerm_client_config.current.client_id) == "" ||
    lower(trimspace(data.azurerm_client_config.current.client_id)) == local.azure_cli_client_id
    ? "User"
    : "ServicePrincipal"
  )
  st_dns_zone_name = "privatelink.file.core.windows.net"
  # VNet links for Storage DNS zone
  st_vnet_links_map = merge(
    {
      spoke = {
        name                 = "st-spoke-link"
        virtual_network_id   = var.spoke_vnet_resource_id
        registration_enabled = false
      }
    },
    var.hub_peering_enabled ? {
      hub = {
        name                 = "st-hub-link"
        virtual_network_id   = var.hub_vnet_resource_id
        registration_enabled = false
      }
    } : {}
  )
  tags = var.tags
  # AcrPull built-in role definition ID
  acr_pull_role_definition_guid = "7f951dda-4ed3-4680-a7ca-43fe172d538d"
  # Whether to create ACR-related resources (UAI, DNS zone, etc.)
  container_registry_used = var.container_registry_enabled || var.existing_container_registry_resource_id != null
  # Extract the ACR name from the existing resource ID (last segment)
  existing_container_registry_name = var.existing_container_registry_resource_id != null ? element(split("/", var.existing_container_registry_resource_id), length(split("/", var.existing_container_registry_resource_id)) - 1) : null
  existing_container_registry_used = !var.container_registry_enabled && var.existing_container_registry_resource_id != null
  # Private endpoints are always created for a new ACR, and optionally for an existing one
  container_registry_private_endpoint_enabled = var.container_registry_enabled || (local.existing_container_registry_used && var.existing_container_registry_private_endpoint_enabled)
  # Only create the ACR private DNS zone when a private endpoint is needed and no existing zone is supplied
  container_registry_private_dns_zone_created = local.container_registry_private_endpoint_enabled && var.container_registry_private_dns_zone_resource_id == null
  container_registry_private_dns_zone_resource_id = (
    var.container_registry_private_dns_zone_resource_id != null ? var.container_registry_private_dns_zone_resource_id :
    local.container_registry_private_dns_zone_created ? module.acr_dns_zone[0].resource_id : null
  )
}

# Get current Azure context for Key Vault RBAC
data "azurerm_client_config" "current" {}

# Read the existing registry so the real login server is used (it differs when domain name label protection is enabled)
data "azapi_resource" "existing_container_registry" {
  count = local.existing_container_registry_used ? 1 : 0

  resource_id            = var.existing_container_registry_resource_id
  type                   = "Microsoft.ContainerRegistry/registries@2023-07-01"
  response_export_values = ["properties.loginServer"]
}

###############################################
# Container Registry (ACR)                    #
###############################################

module "acr_uai" {
  source  = "Azure/avm-res-managedidentity-userassignedidentity/azurerm"
  version = "0.6.0"
  count   = local.container_registry_used ? 1 : 0

  location            = var.location
  name                = var.resources_names.containerRegistryUserAssignedIdentity
  resource_group_name = var.resource_group_name
  enable_telemetry    = var.enable_telemetry
  tags                = local.tags
}

module "acr_dns_zone" {
  source  = "Azure/avm-res-network-privatednszone/azurerm"
  version = "0.6.0"
  count   = local.container_registry_private_dns_zone_created ? 1 : 0

  domain_name           = local.acr_dns_zone_name
  parent_id             = var.resource_group_id
  enable_telemetry      = var.enable_telemetry
  location              = var.location
  tags                  = local.tags
  virtual_network_links = local.acr_vnet_links_map
}

module "acr" {
  source  = "Azure/avm-res-containerregistry-registry/azurerm"
  version = "0.9.0"
  count   = var.container_registry_enabled ? 1 : 0

  location            = var.location
  name                = var.resources_names.containerRegistry
  resource_group_name = var.resource_group_name
  admin_enabled       = false
  diagnostic_settings = var.enable_diagnostics ? {
    acr = {
      name                  = "acr-log-analytics"
      workspace_resource_id = var.log_analytics_workspace_id
      log_groups            = ["allLogs"]
      metric_categories     = ["AllMetrics"]
    }
  } : {}
  enable_telemetry      = var.enable_telemetry
  enable_trust_policy   = false
  export_policy_enabled = false
  managed_identities = {
    system_assigned            = true
    user_assigned_resource_ids = [module.acr_uai[0].resource_id]
  }
  network_rule_bypass_option = "AzureServices"
  private_endpoints = {
    pep = {
      name                          = var.resources_names.containerRegistryPep
      subnet_resource_id            = var.spoke_private_endpoint_subnet_resource_id
      private_dns_zone_resource_ids = [local.container_registry_private_dns_zone_resource_id]
    }
  }
  public_network_access_enabled = false
  quarantine_policy_enabled     = true
  retention_policy_in_days      = 7
  role_assignments = {
    acr_pull = {
      role_definition_id_or_name = "AcrPull"
      principal_id               = module.acr_uai[0].principal_id
      principal_type             = "ServicePrincipal"
    }
  }
  sku                     = "Premium"
  tags                    = local.tags
  zone_redundancy_enabled = var.zone_redundant_resources_enabled
}

moved {
  from = module.acr_uai
  to   = module.acr_uai[0]
}

moved {
  from = module.acr_dns_zone
  to   = module.acr_dns_zone[0]
}

moved {
  from = module.acr
  to   = module.acr[0]
}

# When using an existing ACR, assign AcrPull role to the UAI and configure a private endpoint
resource "azapi_resource" "existing_container_registry_acr_pull" {
  count = local.existing_container_registry_used && var.existing_container_registry_role_assignment_enabled ? 1 : 0

  name      = uuidv5("url", "${var.existing_container_registry_resource_id}/${var.resources_names.containerRegistryUserAssignedIdentity}/AcrPull")
  parent_id = var.existing_container_registry_resource_id
  type      = "Microsoft.Authorization/roleAssignments@2022-04-01"
  body = {
    properties = {
      principalId      = module.acr_uai[0].principal_id
      principalType    = "ServicePrincipal"
      roleDefinitionId = "/subscriptions/${split("/", var.existing_container_registry_resource_id)[2]}/providers/Microsoft.Authorization/roleDefinitions/${local.acr_pull_role_definition_guid}"
    }
  }
  schema_validation_enabled = true
}

resource "azapi_resource" "existing_container_registry_private_endpoint" {
  count = local.existing_container_registry_used && var.existing_container_registry_private_endpoint_enabled ? 1 : 0

  location  = var.location
  name      = var.resources_names.containerRegistryPep
  parent_id = var.resource_group_id
  type      = "Microsoft.Network/privateEndpoints@2024-05-01"
  body = {
    properties = {
      subnet = {
        id = var.spoke_private_endpoint_subnet_resource_id
      }
      privateLinkServiceConnections = [
        {
          name = "acr-psc"
          properties = {
            privateLinkServiceId = var.existing_container_registry_resource_id
            groupIds             = ["registry"]
          }
        }
      ]
    }
  }
  schema_validation_enabled = true
  tags                      = local.tags
}

resource "azapi_resource" "existing_container_registry_private_dns_zone_group" {
  count = local.existing_container_registry_used && var.existing_container_registry_private_endpoint_enabled ? 1 : 0

  name      = "default"
  parent_id = azapi_resource.existing_container_registry_private_endpoint[0].id
  type      = "Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-05-01"
  body = {
    properties = {
      privateDnsZoneConfigs = [
        {
          name = "privatelink-azurecr-io"
          properties = {
            privateDnsZoneId = local.container_registry_private_dns_zone_resource_id
          }
        }
      ]
    }
  }
  schema_validation_enabled = true
}

###############################################
# Key Vault                                   #
###############################################

module "kv_dns_zone" {
  source  = "Azure/avm-res-network-privatednszone/azurerm"
  version = "0.6.0"

  domain_name           = local.kv_dns_zone_name
  parent_id             = var.resource_group_id
  enable_telemetry      = var.enable_telemetry
  location              = var.location
  tags                  = local.tags
  virtual_network_links = local.kv_vnet_links_map
}

module "kv" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "0.13.2"

  location  = var.location
  name      = var.resources_names.keyVault
  parent_id = var.resource_group_id
  tenant_id = data.azurerm_client_config.current.tenant_id
  diagnostic_settings = var.enable_diagnostics ? {
    kv = {
      name                  = "keyvault-diagnosticSettings"
      workspace_resource_id = var.log_analytics_workspace_id
      log_groups            = ["allLogs"]
      metric_categories     = ["AllMetrics"]
    }
  } : {}
  enable_telemetry                = var.enable_telemetry
  enabled_for_template_deployment = true
  legacy_access_policies_enabled  = false
  network_acls                    = { bypass = "AzureServices", default_action = "Deny" }
  private_endpoints = {
    pep = {
      name                          = var.resources_names.keyVaultPep
      subnet_resource_id            = var.spoke_private_endpoint_subnet_resource_id
      private_dns_zone_resource_ids = [module.kv_dns_zone.resource_id]
    }
  }
  public_network_access_enabled = false
  purge_protection_enabled      = false
  # Grant the current client (Terraform principal) necessary permissions
  role_assignments = {
    terraform_secrets_officer = {
      role_definition_id_or_name = "Key Vault Secrets Officer"
      principal_id               = data.azurerm_client_config.current.object_id
      principal_type             = local.principal_type
    }
  }
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  tags                       = local.tags
}

###############################################
# Storage Account                             #
###############################################

module "st_dns_zone" {
  source  = "Azure/avm-res-network-privatednszone/azurerm"
  version = "0.6.0"

  domain_name           = local.st_dns_zone_name
  parent_id             = var.resource_group_id
  enable_telemetry      = var.enable_telemetry
  location              = var.location
  tags                  = local.tags
  virtual_network_links = local.st_vnet_links_map
}

module "st" {
  source  = "Azure/avm-res-storage-storageaccount/azurerm"
  version = "0.11.0"

  location                 = var.location
  name                     = var.resources_names.storageAccount
  parent_id                = var.resource_group_id
  account_kind             = "StorageV2"
  account_replication_type = "ZRS"
  account_tier             = "Standard"
  diagnostic_settings_storage_account = var.enable_diagnostics ? {
    sa = {
      name                  = "storage-diagnosticSettings"
      workspace_resource_id = var.log_analytics_workspace_id
      metrics = [{
        category = "Transaction"
      }]
    }
  } : {}
  enable_telemetry = var.enable_telemetry
  network_rules = {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  private_endpoints = {
    file = {
      name                          = "storage-pep"
      subnet_resource_id            = var.spoke_private_endpoint_subnet_resource_id
      subresource_name              = "file"
      private_dns_zone_resource_ids = [module.st_dns_zone.resource_id]
    }
  }
  public_network_access_enabled = false
  shared_access_key_enabled     = true
  tags                          = local.tags
}

# File shares - using AzAPI for AVM v1.0 compliance
resource "azapi_resource" "file_share" {
  for_each = toset(["smbfileshare"])

  name      = each.value
  parent_id = "${module.st.resource_id}/fileServices/default"
  type      = "Microsoft.Storage/storageAccounts/fileServices/shares@2023-05-01"
  body = {
    properties = {
      shareQuota = 100
    }
  }
  schema_validation_enabled = true
}
