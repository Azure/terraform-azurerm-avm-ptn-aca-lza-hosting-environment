# Defaults

This example deploys the ACA LZA module using its default optional settings. It supplies the required observability choices and virtual network address ranges, plus the Application Gateway subnet required by the default ingress configuration.

The module creates its own resource group and unique resource names. Application Gateway ingress, zone redundancy, and Log Analytics workspace replication retain their module defaults. No hub, jumpbox, or sample application is enabled.

## Test setup

`location` and `enable_telemetry` are test-harness controls, separate from the scenario inputs. The default region is Sweden Central; any override must support the default features.

The AzAPI provider is configured for the module's ARM operations. AzureRM configuration is retained only because the existing module and its dependencies still require it; this example adds no AzureRM resources or data sources.

This is the required E2E scenario for this pattern module. On a same-repository pull request, `PR: Run Required E2E Tests` selects this example, while `PR: Run All E2E Tests` also selects the other runnable examples. E2E runs deploy, check idempotency, and destroy the resources.
