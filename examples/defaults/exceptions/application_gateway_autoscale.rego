package Azure_Proactive_Resiliency_Library_v2

import rego.v1

# Preserve the module's current autoscale defaults (minimum 1, maximum 3).
# This baseline example accepts the deviation from APRL's minimum greater than 1.
# The AzAPI policy also reads min_capacity instead of ARM's minCapacity:
# https://github.com/Azure/policy-library-avm/pull/58
# Reassess when the policy is fixed and the module's scaling defaults are reviewed.
exception contains rules if {
	rules = ["application_gateway_ensure_autoscale_feature_has_been_enabled"]
}
