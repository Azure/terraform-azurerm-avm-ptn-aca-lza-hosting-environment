# terraform-azurerm-avm-ptn-aca-lza-hosting-environment

This pattern module creates a full Azure Container Apps (ACA) landing zone hosting environment with hub-spoke networking, supporting secure container application deployment scenarios. The module provisions the complete infrastructure including virtual networks, subnets, Azure Container Apps Environment, supporting services (Key Vault, Log Analytics, Application Insights), and optional components like Application Gateway, Azure Front Door, Azure Bastion, and jumpbox VMs for secure access.

## Container image signing

The module disables the registry's deprecated Docker Content Trust policy because Azure rejects enabling it for new registries. Applying this version also disables that policy on existing managed registries. This does not configure replacement signing or verification enforcement. Consumers that require signed images must arrange signing and verification separately; see Microsoft's [transition guidance for Notary Project and Notation](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-content-trust-deprecation).

## Container registry options

By default the module deploys a new Premium Azure Container Registry (ACR) with a user-assigned identity, a private endpoint and a `privatelink.azurecr.io` private DNS zone. You can change this behavior with the following inputs.

| Scenario | Inputs |
| --- | --- |
| Deploy a new registry (default) | `container_registry_enabled = true` |
| Skip the registry entirely | `container_registry_enabled = false` |
| Use an existing registry | `container_registry_enabled = false` and `existing_container_registry_resource_id = "<registry resource ID>"` |

When using an existing registry, the module creates a user-assigned identity, assigns it `AcrPull` on the registry and creates a private endpoint to it in the spoke. The registry must be Premium SKU. Deploying requires permission to create role assignments on, and approve private endpoint connections for, the registry.

```hcl
module "aca_lza_hosting" {
  source = "Azure/avm-ptn-aca-lza-hosting-environment/azurerm"

  # ... required inputs ...

  container_registry_enabled              = false
  existing_container_registry_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-shared/providers/Microsoft.ContainerRegistry/registries/sharedregistry"
}
```

For centrally managed registries, these optional inputs avoid conflicts with existing platform resources:

- `container_registry_private_dns_zone_resource_id` reuses an existing `privatelink.azurecr.io` zone, for example in a connectivity subscription, instead of creating one. It applies to new and existing registries.
- `existing_container_registry_private_endpoint_enabled = false` skips the private endpoint, and the DNS zone, when the registry is already reachable from the spoke.
- `existing_container_registry_role_assignment_enabled = false` skips the `AcrPull` assignment when it is granted outside the module. Use the `container_registry_user_assigned_identity_principal_id` output to grant it.

Upgrading from a previous version keeps the existing registry. `moved` blocks map its state to the new addresses, so it is not recreated.
