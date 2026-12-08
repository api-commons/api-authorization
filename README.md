# API Authorization Profile

**A jurisdiction-neutral, two-tier, machine-checkable profile for securing APIs with OAuth 2.1 and FAPI 2.0.**

Spec home: [apicommons.org/api-authorization](https://apicommons.org/api-authorization) · Ruleset: [`@api-common/spectral-api-authorization-ruleset`](https://github.com/api-commons/spectral-api-authorization-ruleset) · Registered in [Ruleset Commons](https://rulesets.apicommons.org).

**Implementing this across a government?** Read the **[Government API Authorization Blueprint](./BLUEPRINT.md)**: principles, standards stack, reference architecture, onboarding, an adoption path in phases and a checklist, generalized from Germany's FAAI. It comes with copyable [examples](./examples/) and a machine-readable [`blueprint.json`](./blueprint.json).

Most API programs assert "we use OAuth" and stop there. This profile says *which* OAuth — as a small set of requirements you can **check against the artifacts an API already publishes**, at two assurance tiers, so conformance is a CI lint instead of an annual review. It follows the **profile, don't invent** posture: every requirement grounds in an existing IETF or OpenID standard; this document only *composes and tiers* them. It was generalized from Germany's federal [*Föderale API-Autorisierungsinfrastruktur*](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur) security profiles into a standard-neutral form any API program — public or private — can adopt. A jurisdiction-specific variant (e.g. a US-government profile keyed to FIPS-199 impact levels) layers on top of this; this document names no jurisdiction.

## Two tiers

| Tier | Grounded in | For |
|---|---|---|
| **`normal`** | [RFC 9700](https://datatracker.ietf.org/doc/html/rfc9700) (OAuth 2.0 Security BCP) + [OAuth 2.1](https://datatracker.ietf.org/doc/html/draft-ietf-oauth-v2-1) hardening | the default baseline for any API using OAuth |
| **`high`** | [FAPI 2.0 Security Profile](https://openid.net/specs/fapi-2_0-security-profile.html), with `normal` as its floor | high-assurance, cross-boundary, or M2M-at-scale APIs |

`high` is a strict superset. An assertion names a tier: `conformsTo: https://apicommons.org/api-authorization/high`. The ruleset has an entry file per tier for each target (`*-normal.yaml`, `*-high.yaml`; the un-suffixed default is `high`), so an API is linted against the tier it is classified at.

## Three lint targets

The posture lives in three artifacts, so conformance is checked against each:

- **Target A — OpenAPI** (3.x): security-scheme contract, global/operation `security`, declared scopes, transport, and the shape of OAuth flows (which lets us ban `implicit`/`password`).
- **Target B — OAuth 2.0 Authorization Server Metadata** ([RFC 8414](https://datatracker.ietf.org/doc/html/rfc8414), `/.well-known/oauth-authorization-server` or `/.well-known/openid-configuration`): client-auth methods, DPoP/sender-constraining, PAR, PKCE, response types, the mix-up `iss` parameter, signing algorithms, endpoint discovery.
- **Target C — OAuth 2.0 Protected Resource Metadata** ([RFC 9728](https://www.rfc-editor.org/rfc/rfc9728), `/.well-known/oauth-protected-resource` on the API): the resource identifier, which authorization servers issue its tokens, how tokens are presented, and whether sender-constrained tokens are required.

Many programs publish an OpenAPI but not their AS metadata; requirement **AZ-META-1** is that the AS metadata be published at all, precisely so Target B becomes checkable. **RS-META-1** does the same for the API side and Target C.

## Requirements

Each requirement: **ID · tier · target · keyword · grounding clause.** The machine-readable form is [`profile.json`](./profile.json); the executable form is the [ruleset](https://github.com/api-commons/spectral-api-authorization-ruleset). Keywords follow RFC 2119 / RFC 8174; severity maps MUST → `error`, SHOULD → `warn`.

### Transport
- **TLS-1** · normal · A,B · MUST — all endpoints (API servers, token/authorization/AS-metadata `issuer`, OAuth flow URLs) use `https`. *(RFC 9700 §2.6; OAuth 2.1 §1.7)*

### Grant & response types
- **GRANT-1** · normal · A,B · MUST NOT — the `implicit` grant / `token` response type is not offered. *(OAuth 2.1; RFC 9700 §2.1.2)*
- **GRANT-2** · normal · A,B · MUST NOT — the resource-owner `password` grant is not offered. *(OAuth 2.1; RFC 9700 §2.4)*
- **GRANT-3** · normal · A · MUST — OAuth2 flows are limited to `authorizationCode` and `clientCredentials`. *(OAuth 2.1 §1.3)*
- **RESP-1** · high · B · MUST — `response_types_supported` is `code` only. *(FAPI 2.0 §5.3)*
- **ISS-1** · high · B · MUST — authorization-response `iss` parameter is supported. *(RFC 9207; FAPI 2.0)*

### PKCE
- **PKCE-1** · normal · B · SHOULD — PKCE is supported. *(RFC 9700 §2.1.1; RFC 7636)*
- **PKCE-2** · high · B · MUST — PKCE with `S256` is supported. *(FAPI 2.0 §5.3)*

### Client authentication
- **CAUTH-1** · high · B · MUST — `private_key_jwt` or mTLS (`tls_client_auth`/`self_signed_tls_client_auth`). *(FAPI 2.0 §5.3; RFC 7523; RFC 8705)*
- **CAUTH-2** · high · B · MUST NOT — shared-secret client auth (`client_secret_*`) is not offered. *(FAPI 2.0 §5.3)*

### Sender-constraining
- **SC-1** · high · B · MUST — access tokens are sender-constrained via DPoP or mTLS; bearer-only is unacceptable at `high`. *(FAPI 2.0 §5.3; RFC 9449; RFC 8705)*
- **SC-2** · normal · B · SHOULD — sender-constraining is supported. *(RFC 9700 §2.2, §4.8)*

### Pushed Authorization Requests
- **PAR-1** · high · B · MUST — PAR is required and its endpoint advertised. *(FAPI 2.0 §5.3; RFC 9126)*
- **PAR-2** · normal · B · MAY — PAR is supported. *(RFC 9126)*

### Tokens & algorithms
- **ALG-1** · normal · B · MUST NOT — `none` signing algorithm is not offered. *(RFC 9700 §2.6; RFC 8725)*
- **ALG-2** · high · B · MUST — asymmetric signing only (e.g. `PS256`, `ES256`, `Ed25519`); no `HS*`. *(FAPI 2.0 §5.4; RFC 8725; RFC 9864)*
- **ALG-3** · normal · B · SHOULD NOT — the polymorphic `EdDSA` identifier is not advertised; use the fully-specified `Ed25519`. *(RFC 9864)* [RFC 9864](https://www.rfc-editor.org/rfc/rfc9864) (Oct 2025) registers fully-specified JOSE identifiers `Ed25519` and `Ed448` and deprecates `EdDSA`, which does not say which curve is meant. FAPI 2.0 was written before RFC 9864 and says "EdDSA (Ed25519 variant)"; this profile adopts the RFC 9864 identifier at `high` alongside PS256/ES256 and treats `EdDSA` as deprecated, not forbidden (a warning, so existing clients can transition). For context: Germany's FAAI has an open proposal to make the same update ([issue #139](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/work_items/139)); FAAI has not decided it.
- **TOK-1** · normal · B · SHOULD — JWT access tokens follow RFC 9068 (`at+jwt`). *(RFC 9068)*

### Scopes & operation security *(OpenAPI-facing; complements OWASP API2/API8)*
- **SEC-1** · normal · A · MUST — every operation is covered by `security` (global or operation-level). *(RFC 9700 §2.3; OWASP API2)*
- **SEC-2** · normal · A · MUST — at least one OAuth2/OIDC security scheme is defined and referenced. *(OAuth 2.1)*
- **SCOPE-1** · normal · A · SHOULD — flows declare named scopes; operations request least-privilege scope(s). *(RFC 9700 §2.3)*

### Authorization-server discoverability
- **AZ-META-1** · normal · B · SHOULD — the AS publishes RFC 8414 metadata (enables every Target-B check). *(RFC 8414)*
- **AZ-META-2** · normal · B · SHOULD — revocation ([RFC 7009](https://datatracker.ietf.org/doc/html/rfc7009)) and introspection ([RFC 7662](https://datatracker.ietf.org/doc/html/rfc7662)) endpoints are advertised. *(dynamic revocation)*

### Resource-server discoverability
- **RS-META-1** · normal SHOULD / high MUST · C — every API (resource server) publishes [RFC 9728](https://www.rfc-editor.org/rfc/rfc9728) Protected Resource Metadata at `/.well-known/oauth-protected-resource`, with an https `resource`, at least one https `authorization_servers` issuer, and `bearer_methods_supported` that does not include `query`; at `high` it also declares `dpop_bound_access_tokens_required: true` (or `tls_client_certificate_bound_access_tokens: true`). *(RFC 9728 §2, §3; RFC 6750 §2.3; RFC 9700 §4.3.2)*

  *Why the tier split:* at `normal` the metadata is a discovery convenience, and its absence leaves the API working but undiscoverable, so SHOULD. At `high` it is the only machine-readable place the API states that it rejects bearer-only tokens (SC-1 on the resource side), and the place clients and autonomous agents learn which authorization server to trust for this API; without it a high-tier claim cannot be checked from the API alone, so MUST.

## The floor — what this profile does NOT prove

Static conformance is **necessary, not sufficient**. It cannot verify that DPoP proofs are validated, that tokens are truly bound, that the PAR endpoint works, that revocation revokes, or that object-/function-level authorization is correct (that is [OWASP API1/API5](https://github.com/api-commons/spectral-owasp-ruleset)). A clean report means the *declared contract* is not leaving an obvious door open; the rest is owed to code, tests, and the running gateway. Advertising `require_pushed_authorization_requests: true` is proof the server *claims* to require PAR, not proof it enforces it.

## Tooling & conformance

- **Lint it:** [`@api-common/spectral-api-authorization-ruleset`](https://github.com/api-commons/spectral-api-authorization-ruleset) — three targets (OpenAPI, AS metadata, protected-resource metadata), each with a `-normal` and `-high` entry ruleset (the un-suffixed default is `high`), built-in functions only, with fixtures and a passing test harness.
- **Blueprint:** [`BLUEPRINT.md`](./BLUEPRINT.md) + [`blueprint.json`](./blueprint.json) + [`examples/`](./examples/) — how a government rolls this profile out end to end.
- **Machine-readable profile:** [`profile.json`](./profile.json) — every requirement with its tier, target, keyword, grounding clause, and the rule id that enforces it.
- **Declare conformance:** an [APIs.json](https://apisjson.org) entry or an [API Onboarding Descriptor](https://apicommons.org/onboarding) can assert `securityProfile: { conformsTo, tier }`; the ruleset then checks the claim.

## Relationship to the rest of the suite

Complements the [OWASP ruleset](https://github.com/api-commons/spectral-owasp-ruleset) (which covers the security Top 10 broadly, including authorization *outcomes*); this profile covers the *authorization mechanism's* standards conformance at two tiers. Registered in [Ruleset Commons](https://rulesets.apicommons.org) as an adopt-by-reference entry. Referenced from the [API Onboarding Descriptor](https://apicommons.org/onboarding) via its `securityProfile` field.

## Provenance & versioning

`v0.2` (adds RS-META-1, ALG-3 and Ed25519 per RFC 9864; tier-selectable ruleset 0.2.0). Every requirement carries its grounding clause above and in `profile.json`. Owner: API Commons. Source lineage: the German federal API authorization *Sicherheitsvorgaben* (RFC 9700 / FAPI 2.0), generalized. License: Apache-2.0.

## Part of API Commons

A machine-readable building block from **[API Commons](https://apicommons.org)** — open specifications and schemas for the APIs you produce and consume. See all building blocks and tools at **[apicommons.org](https://apicommons.org)** and the tools at **[apicommons.org/tools](https://apicommons.org/tools/)**.

**Related building blocks**
- [spectral-api-authorization-ruleset](https://github.com/api-commons/spectral-api-authorization-ruleset) — the executable Spectral ruleset that lints this profile at both tiers
- [api-onboarding](https://github.com/api-commons/api-onboarding) — the onboarding descriptor that references this profile via `securityProfile`
- [rules](https://github.com/api-commons/rules) — machine-readable governance rules across artifact types
- [policies](https://github.com/api-commons/policies) — the business rationale behind API governance rules

## License

The artifacts in this repository — the schemas, examples, and API descriptions — are
licensed **[CC BY-NC-SA 4.0](LICENSE)** (Attribution–NonCommercial–ShareAlike).

API Commons licenses **artifacts** under CC BY-NC-SA 4.0 and **code** under Apache-2.0.
