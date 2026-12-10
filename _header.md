# terraform-azurerm-avm-ptn-aca-lza-hosting-environment

This pattern module creates a full Azure Container Apps (ACA) landing zone hosting environment with hub-spoke networking, supporting secure container application deployment scenarios. The module provisions the complete infrastructure including virtual networks, subnets, Azure Container Apps Environment, supporting services (Key Vault, Log Analytics, Application Insights), and optional components like Application Gateway, Azure Front Door, Azure Bastion, and jumpbox VMs for secure access.

## Container image signing

The module disables the registry's deprecated Docker Content Trust policy because Azure rejects enabling it for new registries. Applying this version also disables that policy on existing managed registries. This does not configure replacement signing or verification enforcement. Consumers that require signed images must arrange signing and verification separately; see Microsoft's [transition guidance for Notary Project and Notation](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-content-trust-deprecation).
