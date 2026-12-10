# Defaults

This example deploys the ACA LZA module using its default optional settings, except for the test teardown override described below. It supplies the required observability choices and virtual network address ranges, plus the Application Gateway subnet required by the default ingress configuration.

The module creates its own resource group and unique resource names. Application Gateway ingress and zone redundancy retain their module defaults. No hub, jumpbox, or sample application is enabled.

## Test setup

`location` and `enable_telemetry` are test-harness controls, separate from the scenario inputs. The default region is Sweden Central; any override must support the default features.

The example explicitly sets `log_analytics_workspace_replication_enabled = false` because Azure does not allow deleting a replicated workspace. This teardown-related deviation leaves the module's production default unchanged, but means this example does not test cross-region workspace replication. Existing replicated workspaces must have replication disabled before deletion; this override does not clean up resources left by earlier failed runs.

The AzAPI provider is configured for the module's ARM operations. AzureRM configuration is retained only because the existing module and its dependencies still require it; this example adds no AzureRM resources or data sources.

This is the required E2E scenario for this pattern module. On a same-repository pull request, `PR: Run Required E2E Tests` selects this example, while `PR: Run All E2E Tests` also selects the other runnable examples. E2E runs deploy, check idempotency, and destroy the resources.

## Policy exception

This example retains the module's Application Gateway autoscale minimum of 1 and maximum of 3. It has an example-local exception for `application_gateway_ensure_autoscale_feature_has_been_enabled`: the minimum does not meet APRL's recommendation of greater than 1, and the AzAPI policy also has a [field-name defect](https://github.com/Azure/policy-library-avm/pull/58). Reassess the exception when the policy is fixed and the module's scaling defaults are reviewed. No other policy rules are exempted by this exception.
