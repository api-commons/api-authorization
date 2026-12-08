# Conformance Test Plan

*Illustrative.* How an agency checks an API and its authorization server against this profile. It is in three layers. Layer 1 is automated and is shipped by API Commons. Layers 2 and 3 use OpenID Foundation tooling and the agency's own tests. FAAI's binding-status working group ([B-2026/16-IT](https://www.it-planungsrat.de/beschluss/b-2026-16-it), report due at the IT-Planungsrat's 52nd session) has not yet published how Germany will test conformance. Self-attestation, certification on the Brazil Open Finance model, and anything between are all still possible.

## Layer 1 — Static conformance of what is published (CI, every change)

Run the [`@api-common/spectral-api-authorization-ruleset`](https://github.com/api-commons/spectral-api-authorization-ruleset) against all three lint targets, using the entry ruleset for the API's declared tier (`-normal` or `-high`; the un-suffixed default is `high`). The ruleset runs on the Spectral engine through the `openlint` CLI:

```sh
npm i -D @api-common/spectral-api-authorization-ruleset openlint
R=node_modules/@api-common/spectral-api-authorization-ruleset
T=high   # or normal: the tier the API is classified at
# Target A: the OpenAPI description
npx openlint lint openapi.yaml -r $R/api-authorization-openapi-$T.yaml
# Target B: the live AS metadata (RFC 8414)
curl -s https://auth.agency.example.gov/.well-known/oauth-authorization-server > as-metadata.json
npx openlint lint as-metadata.json -r $R/api-authorization-oauth-metadata-$T.yaml
# Target C: the API's protected-resource metadata (RFC 9728, RS-META-1)
curl -s https://api.registers.example.gov/.well-known/oauth-protected-resource > resource-metadata.json
npx openlint lint resource-metadata.json -r $R/api-authorization-resource-metadata-$T.yaml
```

Results on the examples in this folder (run 2026-12-07 against ruleset 0.2.0):

| File | `-normal` | `-high` |
|---|---|---|
| `openapi-security.yaml` | no findings | no findings |
| `as-metadata-normal.json` | no findings | 1 error: `authz-meta-par-required` (PAR-1, a **high** requirement; expected, this is a normal-tier server) |
| `as-metadata-high.json` (advertises `Ed25519`) | no findings | no findings |
| `protected-resource-metadata.json` | no findings | no findings |

Lint each API against its own tier: a correct `normal` document is clean on `-normal` and fails `-high` only on high-tier ids. [`profile.json`](../profile.json) maps every rule id to its tier and lists the ruleset file per target and tier.

Pass criteria: zero errors on the requirement ids of the declared tier, with every remaining warning recorded as a waiver.

## Layer 2 — Protocol conformance of the running servers (before go-live, then yearly)

- Run the [OpenID Foundation FAPI 2.0 conformance suite](https://openid.net/certification/) against the authorization server: the Security Profile test plans with `private_key_jwt` and DPoP. Final FAPI 2.0 conformance tests have been available [since July 2025](https://openid.net/fapi2-0-final-conformance-tests-available/).
- Test the AuthZEN PDP against the interop scenarios of the [AuthZEN working group](https://openid.net/wg/authzen/). FAAI recommends AuthZEN between PEP and PDP (ADR-013).
- Note where your profile is **stricter than FAPI 2.0**, as Germany's is (Annex B of the high profile: RSA ≥ 3000 bits, EC ≥ 250 bits per BSI TR-02102-2, BCP 195 cipher suites mandatory for clients). The OIDF suite will not test those additions. Add your own checks.

## Layer 3 — Behavior the documents cannot prove (agency test suite)

The profile's README is explicit that static conformance is necessary, not sufficient. Write negative tests for:

| Test | Expected | Profile id / source |
|---|---|---|
| Call the API with a valid DPoP token but a proof signed by another key | 401 | SC-1 |
| Replay a DPoP proof (same `jti`) | 401 | RFC 9449 §11.1 |
| Send the access token as a query parameter | rejected | FAAI high 5.3.4(2) |
| Authorization request without PAR | rejected | PAR-1 |
| Reuse an authorization code | rejected; tokens issued from it revoked | FAAI high 5.3.2.2(9) |
| Client assertion with `aud` as an array | rejected | FAAI high 5.3.2.1(8) |
| JWT with `iat` 61 s in the future | rejected | FAAI high 5.3.2.1(13) |
| Token for a revoked client after a revocation SET | rejected within the agreed window | ADR-022 |
| Change a coarse permission without a log entry | detected by the monitor | ADR-017 |
| PDP keeps deciding with the PAP unreachable | decisions continue from cache | ADR-023 |

## Declaring the result

Publish the tier in an [API Onboarding Descriptor](https://github.com/api-commons/api-onboarding) `securityProfile` (`conformsTo: https://apicommons.org/api-authorization/high`) or in an APIs.json entry, with a link to the latest run of Layers 1 and 2.
