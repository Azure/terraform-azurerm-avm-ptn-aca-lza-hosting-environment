mock_provider "azapi" {
  mock_data "azapi_client_config" {
    defaults = {
      subscription_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000"
    }
  }
}
mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      client_id = "00000000-0000-0000-0000-000000000003"
      tenant_id = "00000000-0000-0000-0000-000000000000"
      object_id = "00000000-0000-0000-0000-000000000001"
    }
  }
}

override_module {
  target  = module.kv
  outputs = { resource_id = "/subscriptions/0/resourceGroups/rg/providers/Microsoft.KeyVault/vaults/kv1", name = "kv1", uri = "https://kv1.vault.azure.net/" }
}
override_module {
  target  = module.st
  outputs = { resource_id = "/subscriptions/0/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/st1", name = "st1", resource = {} }
}
override_module {
  target  = module.acr
  outputs = { resource_id = "/subscriptions/0/resourceGroups/rg/providers/Microsoft.ContainerRegistry/registries/acr1", name = "acr1" }
}
override_module {
  target  = module.acr_uai
  outputs = { resource_id = "/subscriptions/0/resourceGroups/rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/uai", principal_id = "00000000-0000-0000-0000-000000000002" }
}
override_module {
  target  = module.acr_dns_zone
  outputs = { resource_id = "/subscriptions/0/resourceGroups/rg/providers/Microsoft.Network/privateDnsZones/privatelink.azurecr.io" }
}

override_data {
  target = data.azapi_resource.existing_container_registry[0]
  values = {
    output = { properties = { loginServer = "myacr-abc123.azurecr.io" } }
  }
}

variables {
  enable_diagnostics                        = false
  enable_telemetry                          = false
  location                                  = "westeurope"
  resource_group_id                         = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg"
  resource_group_name                       = "rg"
  spoke_private_endpoint_subnet_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/virtualNetworks/v/subnets/s"
  spoke_vnet_resource_id                    = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.Network/virtualNetworks/v"
  resources_names = {
    resourceGroup                         = "rg"
    containerRegistry                     = "acr1"
    containerRegistryPep                  = "pep"
    containerRegistryUserAssignedIdentity = "uai"
    keyVault                              = "kv1"
    keyVaultPep                           = "kvpep"
    storageAccount                        = "st1"
  }
}

run "default_deploys_registry_and_zone" {
  command = plan

  module {
    source = "./modules/supporting_services"
  }

  assert {
    condition     = length(module.acr) == 1 && length(module.acr_uai) == 1 && length(module.acr_dns_zone) == 1
    error_message = "By default a new registry, identity and DNS zone should be deployed."
  }
  assert {
    condition     = length(azapi_resource.existing_container_registry_private_endpoint) == 0
    error_message = "No existing-registry private endpoint should be created by default."
  }
}

run "existing_and_new_registry_rejected" {
  command = plan

  module {
    source = "./modules/supporting_services"
  }

  variables {
    existing_container_registry_resource_id = "/subscriptions/11111111-1111-1111-1111-111111111111/resourceGroups/r/providers/Microsoft.ContainerRegistry/registries/MyAcr"
  }

  expect_failures = [var.existing_container_registry_resource_id]
}

run "invalid_dns_zone_rejected" {
  command = plan

  module {
    source = "./modules/supporting_services"
  }

  variables {
    container_registry_private_dns_zone_resource_id = "/subscriptions/1/resourceGroups/hub/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
  }

  expect_failures = [var.container_registry_private_dns_zone_resource_id]
}

run "existing_registry_defaults" {
  command = plan

  module {
    source = "./modules/supporting_services"
  }

  variables {
    container_registry_enabled              = false
    existing_container_registry_resource_id = "/subscriptions/11111111-1111-1111-1111-111111111111/resourceGroups/r/providers/Microsoft.ContainerRegistry/registries/MyAcr"
  }

  assert {
    condition     = length(module.acr) == 0 && length(module.acr_dns_zone) == 1 && length(azapi_resource.existing_container_registry_private_endpoint) == 1 && length(azapi_resource.existing_container_registry_acr_pull) == 1
    error_message = "An existing registry should get an identity, DNS zone, private endpoint and AcrPull assignment."
  }
  assert {
    condition     = azapi_resource.existing_container_registry_acr_pull[0].body.properties.roleDefinitionId == "/subscriptions/11111111-1111-1111-1111-111111111111/providers/Microsoft.Authorization/roleDefinitions/7f951dda-4ed3-4680-a7ca-43fe172d538d"
    error_message = "AcrPull should be scoped to the existing registry's subscription."
  }
  assert {
    condition     = output.container_registry_login_server == "myacr-abc123.azurecr.io"
    error_message = "The login server should be read from the existing registry."
  }
}

run "existing_registry_with_shared_dns_zone" {
  command = plan

  module {
    source = "./modules/supporting_services"
  }

  variables {
    container_registry_enabled                      = false
    existing_container_registry_resource_id         = "/subscriptions/1/resourceGroups/r/providers/Microsoft.ContainerRegistry/registries/MyAcr"
    container_registry_private_dns_zone_resource_id = "/subscriptions/1/resourceGroups/hub/providers/Microsoft.Network/privateDnsZones/privatelink.azurecr.io"
  }

  assert {
    condition     = length(module.acr_dns_zone) == 0 && azapi_resource.existing_container_registry_private_dns_zone_group[0].body.properties.privateDnsZoneConfigs[0].properties.privateDnsZoneId == var.container_registry_private_dns_zone_resource_id
    error_message = "The supplied DNS zone should be used and no new zone created."
  }
}

run "existing_registry_without_endpoint_or_role" {
  command = plan

  module {
    source = "./modules/supporting_services"
  }

  variables {
    container_registry_enabled                           = false
    existing_container_registry_resource_id              = "/subscriptions/1/resourceGroups/r/providers/Microsoft.ContainerRegistry/registries/MyAcr"
    existing_container_registry_private_endpoint_enabled = false
    existing_container_registry_role_assignment_enabled  = false
  }

  assert {
    condition     = length(module.acr_dns_zone) == 0 && length(azapi_resource.existing_container_registry_private_endpoint) == 0 && length(azapi_resource.existing_container_registry_acr_pull) == 0
    error_message = "Disabling the toggles should skip the endpoint, DNS zone and role assignment."
  }
  assert {
    condition     = output.container_registry_uai_principal_id == "00000000-0000-0000-0000-000000000002"
    error_message = "The identity principal ID should be exposed so AcrPull can be granted externally."
  }
}

run "no_registry" {
  command = plan

  module {
    source = "./modules/supporting_services"
  }

  variables {
    container_registry_enabled = false
  }

  assert {
    condition     = length(module.acr_uai) == 0 && output.container_registry_uai_id == null
    error_message = "No registry resources should be created when the registry is disabled."
  }
}
