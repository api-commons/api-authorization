# Blueprint examples

Copyable artifacts for the [Government API Authorization Blueprint](../BLUEPRINT.md). **Every file here is illustrative** (hostnames end in `example.gov`, keys are sample values) unless a line says it is quoted from FAAI. Where FAAI, Germany's *Föderale API-Autorisierungsinfrastruktur*, has published a decision, the example follows it and cites the ADR or profile section. Where FAAI is silent, the file says so and the choice is API Commons'.

| File | What it is | Grounded in | Validated |
|---|---|---|---|
| [`as-metadata-normal.json`](./as-metadata-normal.json) | RFC 8414 AS metadata, `normal` tier | RFC 9700; FAAI Schutzbedarf Normal | JSON parses; ruleset `-normal`: clean; `-high`: 1 error, PAR-1 (expected, see test plan) |
| [`as-metadata-high.json`](./as-metadata-high.json) | RFC 8414 AS metadata, `high` tier | FAAI Schutzbedarf Hoch 5.3.2 (PAR required, code only, S256, `iss`, `private_key_jwt`, DPoP), 5.4.1 algorithms | JSON parses; ruleset `-normal` and `-high`: clean |
| [`protected-resource-metadata.json`](./protected-resource-metadata.json) | RFC 9728 metadata for a resource server | RFC 9728, profile RS-META-1 (FAAI does not reference it) | JSON parses; ruleset `-normal` and `-high`: clean |
| [`openapi-security.yaml`](./openapi-security.yaml) | OpenAPI security declaration (Target A) | profile SEC-1, SEC-2, GRANT-3, SCOPE-1 | ruleset: clean |
| [`software-statement.claims.json`](./software-statement.claims.json) | Decoded software statement claims, key embedded | FAAI ADR-004; RFC 7591 §2.3 | JSON parses |
| [`dcr-request.http`](./dcr-request.http) | Dynamic client registration with the statement | RFC 7591; FAAI ADR-004 | — |
| [`dpop-token-request.http`](./dpop-token-request.http) | `client_credentials` + `private_key_jwt` + DPoP, then an API call | FAAI ADR-002, ADR-003; high profile 5.3.3, 5.3.4 | — |
| [`authzen-evaluation-request.json`](./authzen-evaluation-request.json) / [`-response.json`](./authzen-evaluation-response.json) | PEP → PDP evaluation | AuthZEN 1.0; FAAI gateway pattern, ADR-013 | JSON parses |
| [`pdp-policy.rego`](./pdp-policy.rego) | Coarse-grained platform policy, deny-overrides, implicit deny, union of scopes | FAAI authorization model, ADR-010, ADR-023. **Policy language not chosen by FAAI** | not compiled (no `opa` on the build machine) |
| [`ssf-security-event.json`](./ssf-security-event.json) | Key-revocation Security Event Token | FAAI ADR-022; SSF 1.0, CAEP 1.0 | JSON parses |
| [`transparency-log-entry.json`](./transparency-log-entry.json) | Permission-change log leaf, no personal data | FAAI ADR-017, ADR-020, ADR-021 | JSON parses |
| [`protection-level-worksheet.md`](./protection-level-worksheet.md) | Classify an API into a tier | FAAI Schutzbedarf model; questionnaire is API Commons' | — |
| [`adr-template.md`](./adr-template.md) | MADR 4.0.0 template + FAAI's 23 questions and answers | FAAI ADR-000 … ADR-023 | — |
| [`attacker-model-template.md`](./attacker-model-template.md) | Attacker model and safeguard catalog | FAAI BCP / FAPI attacker models | — |
| [`conformance-test-plan.md`](./conformance-test-plan.md) | Three-layer test plan | profile.json, ruleset, OIDF suites | ran Layer 1 on these files |

**Algorithm note.** `as-metadata-high.json` advertises `Ed25519`, the fully specified JOSE identifier from [RFC 9864](https://www.rfc-editor.org/rfc/rfc9864) (October 2025). FAAI's high profile still says "`EdDSA` (Ed25519 variant)" and notes that no fully specified identifier existed when it was written. [Open CoDE issue #139](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/work_items/139) (20 Oct 2026, open) proposes the update. Accept `EdDSA` from existing clients during a transition. The profile adopts `Ed25519` at `high` (ALG-2) and the ruleset warns, not errors, on `EdDSA` (ALG-3).
