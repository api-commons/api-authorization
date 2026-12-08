# ILLUSTRATIVE. A coarse-grained platform policy in Rego (Open Policy Agent).
#
# FAAI has NOT chosen a policy language: the Sopra Steria consultation feedback
# (Open CoDE issue #114) lists DMN vs OPA/Rego vs Cedar as still open. Rego is
# used here only because FAAI ADR-023 describes OPA-bundle-style selective /
# long polling for PDP synchronization. Translate freely to Cedar or ALFA.
#
# Semantics taken from FAAI's published authorization model:
#   - one or more policies per target API, each with an effect (permit/deny)
#   - client attributes are the deciding criteria
#   - combining algorithm: deny-overrides; default: implicit deny
#   - on several matching permits, granted scopes are the UNION
# Input is the AuthZEN evaluation request (examples/authzen-evaluation-request.json).

package apicommons.example.platform

import rego.v1

default decision := false

# --- permit rules: each yields the scopes it grants ---------------------------

permits contains {"id": "pol-register-lookup-social-benefits", "scopes": {"register.lookup"}} if {
	input.resource.properties.api == "https://api.registers.example.gov"
	input.action.name == "GET"
	"social-benefits" in input.subject.properties.regulatory_function
	input.subject.properties.agency_type in {"municipality", "state-agency"}
}

permits contains {"id": "pol-register-update-registry-office", "scopes": {"register.update"}} if {
	input.resource.properties.api == "https://api.registers.example.gov"
	input.action.name in {"PUT", "PATCH"}
	"registration-office" in input.subject.properties.regulatory_function
}

# --- deny rules: any match overrides every permit ----------------------------

denies contains "deny-protection-level-mismatch" if {
	input.subject.properties.protection_level != "high"
}

denies contains "deny-scope-not-in-token" if {
	not input.resource.properties.required_scope in input.subject.properties.scope
}

# --- combining: deny-overrides, implicit deny, union of scopes ---------------

granted_scopes := {s | some p in permits; some s in p.scopes}

decision if {
	count(permits) > 0
	count(denies) == 0
	input.resource.properties.required_scope in granted_scopes
}

# AuthZEN response body
response := {
	"decision": decision,
	"context": {
		"policy_ids": [p.id | some p in permits],
		"denied_by": [d | some d in denies],
		"granted_scopes": [s | some s in granted_scopes],
	},
}
