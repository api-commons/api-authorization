# Government API Authorization Blueprint

**How a government (national, state, city or EU body) can set up federated API authorization without building its own: profile open standards, publish the metadata, onboard clients once, decide locally, and log everything that matters.**

This blueprint generalizes the public work of Germany's **Föderale API-Autorisierungsinfrastruktur (FAAI)**, the Federal API Authorization Infrastructure. FAAI is led by **[FITKO](https://www.fitko.de)** (Föderale IT-Kooperation), with **Alexander Hoose** as accountable project owner and lead architect. **Roland Baum** ([umbrella.associates](https://umbrella.associates)) is lead authorization architect. Saxony-Anhalt is the responsible state, and the work is steered by the **IT-Planungsrat** (IT Planning Council). Their deliverables are open on Open CoDE: <https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur>.

> **API Commons does not speak for FITKO, the FAAI team or the IT-Planungsrat.** This document reads their published material and restates it in jurisdiction-neutral form. Wherever it says "FAAI decided", it links the decision. Anything FAAI has not published is labeled as API Commons' own suggestion or marked *unconfirmed*. Read the originals, which are in German, before relying on a detail. Source state as read: FAAI `main` at commit [`8545f11f`](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/commit/8545f11f) (1 Sep 2026), project activity to 20 Oct 2026, IT-Planungsrat decisions to the 51st session (25 Nov 2026). Compiled 7 Dec 2026.

The machine-readable form of this blueprint is [`blueprint.json`](./blueprint.json). The requirements it points to are in the [API Authorization Profile](./README.md) ([`profile.json`](./profile.json)). The copyable artifacts are in [`examples/`](./examples/).

---

## 1. Why

**Every agency reinventing authorization is expensive and less secure.** In a federation, every base service eventually answers the same four questions on its own: how do I authorize my consumers, how do I authorize myself to another service, how does a consumer register with me, and how are all those secrets managed? FAAI's analysis names the costs of answering them separately: extra implementation cost, extra registration cost, an obstacle to an API-first ecosystem, and security risk from weak point solutions ([FAAI README](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/README.md); [target architecture, long form](https://www.it-planungsrat.de/fileadmin/beschluesse/2026/Beschluss_2026_16_API-Autorisierungsinfrastruktur_Langfassung_Zielarchitektur.pdf)). A software vendor serving 40 municipalities ends up implementing 40 variants of OAuth, and an attacker only has to find the weakest one.

**Agents raise the stakes.** AI agents are confidential clients that act at machine speed, chain calls across agencies, and choose their next action themselves. A bearer token leaked by an agent's tool log can be replayed anywhere, so the controls FAAI picked (sender-constrained tokens, strong client authentication, per-call policy decisions, tamper-evident logs) are the ones agents need. The protocols for agent authorization (MCP's authorization spec, gateway tool policies) are all built on OAuth and on [RFC 9728](https://www.rfc-editor.org/rfc/rfc9728) protected-resource metadata. A government that has profiled OAuth properly is ready for agents. One that has not will have every gateway vendor's private policy dialect forced on it.

## 2. Principles

FAAI publishes 17 architecture principles ([Architekturprinzipien](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/tree/main/Architekturprinzipien)) and 23 ADRs ([Architekturentscheidungen](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/tree/main/Architekturentscheidungen)). The blueprint keeps six principles. Each one comes from specific FAAI principles and decisions:

| Blueprint principle | What it means in practice | FAAI source |
|---|---|---|
| **Profile, don't invent** | Pick existing IETF/OpenID standards and constrain their options. Never write a new protocol. Local extensions are temporary bridges with a path back into standardization. | Principles 1, 2, 4; [ADR-001](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Architekturentscheidungen/ADR-001-Autorisierungsstandard.md) (OAuth 2.0 + qualified FAPI 2.0) |
| **Decide locally** | Coarse-grained platform permissions are central. Fine-grained business permissions belong to the domain that owns the data. Whether the check runs centrally or locally is the domain's call. | Principle 11; ADR-005, ADR-008, ADR-013 |
| **No central runtime dependency** | PDPs decide from cached, signed policy and attribute snapshots and keep deciding when the central control plane is down. Central components are needed for registration and administration, not for each API call. | Principle 8; ADR-011, ADR-023 |
| **Sovereignty** | Open standards and open-source components that can be forked, with operating models in which no single body controls critical security functions. | Principle 9; goal 4 ("secure sovereignty"); ADR-021 (open-source log) |
| **Transparency** | Changes to permissions are recorded in a tamper-evident log that every participant can verify. Trust rests on protocols and processes, not on institutions, so the central operator is in the threat model too. | Principles 7, 15; ADR-017, ADR-020, ADR-021 |
| **Register once, automate onboarding** | A client is vouched for once by a signed software statement, then registers itself at every participating authorization server without a ticket. | Principle 12; ADR-004 |

## 3. The standards stack

Status as of 7 Dec 2026. "FAAI decision" is the ADR or profile section where FAAI adopts the standard. A dash means FAAI does not reference it and the blueprint adds it.

| Standard | Role | Tier | FAAI decision | Status |
|---|---|---|---|---|
| [OAuth 2.0 Security BCP, RFC 9700](https://www.rfc-editor.org/rfc/rfc9700) | Baseline hardening | normal | Schutzbedarf Normal (built on it) | BCP, Jan 2025 |
| [OAuth 2.1](https://datatracker.ietf.org/doc/draft-ietf-oauth-v2-1/) | Consolidated OAuth (no implicit, no password grant) | normal | FAAI high profile, Annex B ("OAuth 2.0 and 2.1") | Internet-Draft, rev -17 (31 Oct 2026), **not yet an RFC** |
| [FAPI 2.0 Security Profile](https://openid.net/specs/fapi-security-profile-2_0-final.html) + [Attacker Model](https://openid.net/specs/fapi-attacker-model-2_0-final.html) | High-assurance profile, formally analyzed | high | ADR-001; Schutzbedarf Hoch und Sehr Hoch (derived from it) | OpenID Final, Feb 2025 ([WG](https://openid.net/wg/fapi/)); [conformance tests](https://openid.net/fapi2-0-final-conformance-tests-available/) |
| [`private_key_jwt`](https://openid.net/specs/openid-connect-core-1_0.html#ClientAuthentication) / [RFC 7523](https://www.rfc-editor.org/rfc/rfc7523) | Client authentication with a signed assertion | high (normal: recommended) | [ADR-002](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Architekturentscheidungen/ADR-002-Client-Authentifizierung.md) (chosen over mTLS, given PKI readiness) | RFC, 2015 |
| [DPoP, RFC 9449](https://www.rfc-editor.org/rfc/rfc9449) | Sender-constrained tokens at the application layer | high (normal: recommended) | [ADR-003](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Architekturentscheidungen/ADR-003-Sender-Constraining.md) | RFC, Sep 2023 |
| [mTLS, RFC 8705](https://www.rfc-editor.org/rfc/rfc8705) | Alternative sender-constraining/client auth; internal links | high (alternative) | ADR-006 (central internal links, limited PKI) | RFC, Feb 2020 |
| [PAR, RFC 9126](https://www.rfc-editor.org/rfc/rfc9126) | Authorization requests pushed over an authenticated back channel | high (required); normal (may) | High profile 5.3.2.2 | RFC, Sep 2021 |
| [PKCE, RFC 7636](https://www.rfc-editor.org/rfc/rfc7636) | Code-injection protection | normal (should), high (S256 must) | Both profiles | RFC, 2015 |
| [Issuer identification, RFC 9207](https://www.rfc-editor.org/rfc/rfc9207) | Mix-up protection | high | High profile 5.3.2.2(7) | RFC, Mar 2022 |
| [AS Metadata, RFC 8414](https://www.rfc-editor.org/rfc/rfc8414) | Discovery; makes conformance checkable | normal | High profile 5.3.2.1(1) (must publish) | RFC, Jun 2018 |
| [Protected Resource Metadata, RFC 9728](https://www.rfc-editor.org/rfc/rfc9728) | API says which AS, scopes and DPoP requirement apply | normal (should), high (must): RS-META-1 (blueprint addition) | — | RFC, Apr 2025 |
| [Dynamic Client Registration, RFC 7591](https://www.rfc-editor.org/rfc/rfc7591) + software statements (§2.3) | Register once, integrate everywhere | normal | [ADR-004](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Architekturentscheidungen/ADR-004-Public-Key-Vertrauen.md) (key inside signed SSA); high profile 5.2.2.1.1 (AS must support all RFC 7591 client metadata) | RFC, Jul 2015 |
| [JWT access tokens, RFC 9068](https://www.rfc-editor.org/rfc/rfc9068) | Self-contained, signed tokens | normal | ADR-012 (signed token + PDP) | RFC, Oct 2021 |
| [JWT BCP, RFC 8725](https://www.rfc-editor.org/rfc/rfc8725) and [fully specified algorithms, RFC 9864](https://www.rfc-editor.org/rfc/rfc9864) | PS256 / ES256 / Ed25519; never `none` | normal / high | High profile 5.4.1 (EdDSA→Ed25519 update proposed, [issue #139](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/work_items/139)) | RFC 9864, Oct 2025 |
| [Rich Authorization Requests, RFC 9396](https://www.rfc-editor.org/rfc/rfc9396) | Structured permissions when scopes are too coarse | high (recommended) | High profile 5.3.2.2, note 5 | RFC, May 2023 |
| [AuthZEN Authorization API 1.0](https://openid.net/specs/authorization-api-1_0-final.html) | Standard PEP→PDP call | both | ADR-013 (recommended for fine-grained) | OpenID Final, [announced 12 Jan 2026](https://openid.net/authorization-api-1-0-final-specification-approved/) |
| XACML roles (PEP/PDP/PAP/PIP) | Separation of duties for authorization | both | ADR-008 … ADR-011 | Architecture pattern |
| [Shared Signals Framework 1.0](https://openid.net/specs/openid-sharedsignals-framework-1_0-final.html), [CAEP 1.0](https://openid.net/specs/openid-caep-1_0-final.html), [RISC 1.0](https://openid.net/specs/openid-risc-1_0-final.html), [SET, RFC 8417](https://www.rfc-editor.org/rfc/rfc8417) | Federation-wide revocation and risk events | both | ADR-022 (re-evaluation gate) | OpenID Final, 29 Aug 2025 |
| Transparency log: [Trillian](https://github.com/google/trillian) / [Tessera](https://github.com/transparency-dev/tessera); concepts from [RFC 9162](https://www.rfc-editor.org/rfc/rfc9162) | Tamper-evident record of permission changes | both | ADR-017, ADR-020, ADR-021 (re-evaluation gate) | Open source; RFC 9162 Experimental; IETF [SCITT](https://datatracker.ietf.org/wg/scitt/about/) still in draft |
| [MADR 4.0.0](https://adr.github.io/madr/) | Decision records | governance | ADR-000 | Stable |

## 4. Reference architecture

```mermaid
flowchart LR
  subgraph Central["Central (registration + administration, NOT on the call path)"]
    REG["Registry / onboarding authority<br/>signs software statements"]
    PAP["PAP<br/>coarse-grained policy admin"]
    TLOG["Transparency log<br/>(Merkle tree, no personal data)"]
    SIG["Signals transmitter<br/>(SSF / CAEP / RISC)"]
  end
  subgraph Domain["Each base service / domain (runs every call)"]
    AS["Authorization server<br/>RFC 8414 metadata, DCR, PAR,<br/>private_key_jwt, DPoP"]
    PEP["PEP<br/>gateway or app"]
    PDP["PDP<br/>cached signed policy bundles"]
    PIP["PIP<br/>attribute sources"]
    RS["Resource server (API)<br/>RFC 9728 metadata"]
  end
  CLIENT["Client: online service,<br/>agency system, AI agent"]

  CLIENT -- "1 SSA (once)" --> REG
  CLIENT -- "2 DCR with SSA" --> AS
  CLIENT -- "3 token request: private_key_jwt + DPoP" --> AS
  CLIENT -- "4 API call: DPoP token + proof" --> PEP
  PEP -- "5 AuthZEN evaluation" --> PDP
  PDP --> PIP
  PEP --> RS
  PAP -- "policy bundles (long polling)" --> PDP
  PAP -- "every coarse change" --> TLOG
  REG -- "SSA issued/revoked" --> TLOG
  SIG -- "revocation SETs" --> AS
  SIG -- "revocation SETs" --> PDP
```

| Role | Responsibility | Central or local | FAAI source |
|---|---|---|---|
| **Registry / onboarding authority** | Verifies the organization and the software, then signs the software statement that carries the client's public key | Central | ADR-004; ADR-014 (permissions owned by the organization); ADR-015/016 (who identifies persons) |
| **Authorization server (AS)** | Issues sender-constrained tokens and publishes RFC 8414 metadata. There can be many; uniformly provided components follow the same profile ("eat your own dog food") | Per domain or shared | ADR-001…003, ADR-005, ADR-007 |
| **Resource server (API)** | Validates token, binding, expiry and revocation; never accepts tokens in query strings | Local | High profile 5.3.4 |
| **PEP** | Enforces decisions at the gateway (coarse: subject, method, route) or in the application (fine: full business context) | Local | Integration patterns; ADR-013 |
| **PDP** | Evaluates policy against attributes. Highly available, multi-tenant, uses signed attribute snapshots, keeps working when the PAP is down | Local (uniform component) | ADR-011, ADR-023 |
| **PAP** | The only write path to policy. Distributes bundles | Central for coarse, domain for fine | ADR-008, ADR-009 (ReBAC for rule administration), ADR-010 |
| **PIP** | Authoritative attributes (agency type, regulatory function, level of assurance) | Wherever the source of truth is | Authorization model; attribute catalog |
| **Transparency log** | Append-only, verifiable log of coarse permission changes and key events. Personal data only in local audit logs | Central, independently monitorable | ADR-017, ADR-020, ADR-021 |
| **Signals** | Pushes revocation and risk events to every AS and PDP | Central transmitter, many receivers | ADR-022 |

## 5. Onboarding: register once, integrate everywhere

FAAI's onboarding rests on [ADR-004](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Architekturentscheidungen/ADR-004-Public-Key-Vertrauen.md). The client's public key travels **inside a signed Software Statement Assertion (SSA)**. FAAI chose this over a certificate with a JWKS endpoint and over a bare JWKS endpoint because the signature protects the key from undetected substitution, every key change requires a new signed SSA (an auditable lifecycle), and no JWKS endpoint has to be run. FAAI notes the cost too: every rotation needs a new SSA.

1. **Organization registers once.** The registry verifies the legal entity through the jurisdiction's identity system (Germany: [MeinUnternehmenskonto](https://mein-unternehmenskonto.de) for legal persons, BundID for natural persons, ADR-015/016) and records who owns the coarse-grained permissions (ADR-014).
2. **Software is vouched for once.** The registry signs an SSA containing the software id, the client's public key (`jwks`), grant types, auth method, DPoP requirement and the organization. Example: [`examples/software-statement.claims.json`](./examples/software-statement.claims.json). *FAAI has not published an SSA claim set; the example's claim names beyond RFC 7591 are assumptions.*
3. **The SSA is logged.** Issuance and revocation go to the transparency log, so a key substitution by an insider is visible (ADR-004 + ADR-017).
4. **Client self-registers at each AS** with RFC 7591 DCR, presenting the SSA. Example: [`examples/dcr-request.http`](./examples/dcr-request.http). *How a client authenticates to the registration endpoint is not settled in FAAI's ADRs (unconfirmed).*
5. **Client gets tokens** with `private_key_jwt` and DPoP. Example: [`examples/dpop-token-request.http`](./examples/dpop-token-request.http).
6. **Rotation and revocation** happen by issuing a new SSA or revoking the old one and broadcasting a Security Event Token. Example: [`examples/ssf-security-event.json`](./examples/ssf-security-event.json).

Publish the API side as well, so a client (or agent) can discover the whole path from the API alone: RFC 9728 metadata on the resource server ([`examples/protected-resource-metadata.json`](./examples/protected-resource-metadata.json)) pointing to the AS's RFC 8414 metadata, and an [API Onboarding Descriptor](https://github.com/api-commons/api-onboarding) declaring `securityProfile.conformsTo`.

## 6. Two protection levels

| | `normal` | `high` |
|---|---|---|
| Grounded in | RFC 9700 + OAuth 2.1 hardening | FAPI 2.0 (formally analyzed), with `normal` as floor |
| FAAI equivalent | [Schutzbedarf Normal](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Vorgaben/Schutzbedarf_normal.md) | [Schutzbedarf Hoch und Sehr Hoch](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Vorgaben/Schutzbedarf_hoch_und_sehr_hoch.md) |
| Grants | authorization code + PKCE, client credentials; never implicit or password | the same, plus confidential clients only; device grant allowed with limits (FAAI 5.5.3) |
| Client auth | strong methods recommended | `private_key_jwt` or mTLS; no shared secrets |
| Tokens | sender-constraining recommended | DPoP or mTLS **only**, bearer is forbidden |
| Front channel | PKCE | PAR required, `response_type=code` only, S256, `iss` returned, codes valid ≤ 60 s |
| Crypto | no `none` | PS256 / ES256 / Ed25519; RSA ≥ 3000 bit, EC ≥ 250 bit in Germany per BSI TR-02102-2 |
| Attacker model | [BCP Attacker Model](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Vorgaben/BCP_Attacker_Model.md) | [FAPI Attacker Model](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Vorgaben/FAPI_Attacker_Model.md) |
| Example metadata | [`as-metadata-normal.json`](./examples/as-metadata-normal.json) | [`as-metadata-high.json`](./examples/as-metadata-high.json) |

Germany keeps one rule that is easy to miss and worth copying (FAAI high 5.5.2): **the client-credentials grant may carry only the client's own permissions, or permissions an organization delegated to it at registration. It must never be used to smuggle per-user authorizations.** When an online service acts for a citizen, use a user-bound grant. Agents acting for a person fall under the same rule.

**Classifying an API.** Use the jurisdiction's existing impact method (Germany: BSI protection-need assessment; US: FIPS 199), then map the result to a tier with [`examples/protection-level-worksheet.md`](./examples/protection-level-worksheet.md). Short version: anything with a "high" impact, write access to authoritative registers or money, cross-level or private-sector callers at scale, or autonomous agents goes to `high`. Placing autonomous agents in the `high` tier is API Commons' position; FAAI has not addressed agents as a client class. FAAI does not publish a questionnaire. The worksheet is API Commons'.

## 7. Governance

- **Every decision is an ADR** in MADR 4.0.0 (FAAI ADR-000), listing the rejected options and the reasons. Start from [`examples/adr-template.md`](./examples/adr-template.md), which lists FAAI's 23 questions and answers so you only write down where you differ.
- **Requirements come from attacker models.** Publish the model with the profile. Template: [`examples/attacker-model-template.md`](./examples/attacker-model-template.md).
- **Consult in public, track feedback as issues.** FAAI consulted publicly until April 2026, and comments from cities (Munich, Hamburg), vendors and security firms are still arriving as Open CoDE issues ([issue list](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/work_items)).
- **Approve first, then make binding.** The IT-Planungsrat approved the requirements ([B-2026/16-IT](https://www.it-planungsrat.de/beschluss/b-2026-16-it), 17 Jun 2026). It then gave making them binding to a separate project group (FIT-AB with BMDS, BSI and FIT-SB) covering timelines, exemptions, transition periods, guidance and training, with a report due at the 52nd session. Copy that two-step approach rather than issuing a mandate by memo.
- **Conformance testing in three layers**: static lint of what is published (the [Spectral ruleset](https://github.com/api-commons/spectral-api-authorization-ruleset) against OpenAPI and AS metadata, with ids from [`profile.json`](./profile.json)); OIDF conformance suites against the running servers; and negative tests for behavior. Plan: [`examples/conformance-test-plan.md`](./examples/conformance-test-plan.md). *How Germany will test conformance (self-attestation or certification) is not yet published.*

## 8. Adoption path

| Phase | Do | Exit criteria |
|---|---|---|
| **0. Assess** | Inventory APIs, their authorization servers and their callers. Classify each API into a tier. Pick a steward body and a public repository for decisions. | Inventory published internally; every API has a tier; steward named; ADR-000 (format) accepted. |
| **1. Profile + publish metadata** | Adopt this profile (or a local variant layered on it) by reference. Every AS publishes RFC 8414 metadata; every API publishes OpenAPI with security declared, plus RFC 9728 metadata. Lint in CI. | 100% of in-scope AS metadata reachable at `/.well-known/`; zero errors for the declared tier's requirement ids; local deviations recorded as ADRs. |
| **2. Onboarding** | Stand up the registry that signs software statements; enable DCR at every AS; move client auth to `private_key_jwt` and tokens to DPoP, starting with `high` APIs. | A new client reaches a second agency's API with no manual ticket; no shared client secrets on `high` APIs; key rotation tested end to end. |
| **3. Policy-based authorization** | Externalize coarse-grained decisions to PDPs speaking AuthZEN; central PAP distributes signed bundles; domains own fine-grained policy. Define the attribute catalog. | Every `high` API's gateway calls a PDP; PDPs survive PAP outage (tested); every decision traces to policy ids. |
| **4. Transparency + signals** | Log coarse permission changes and SSA issuance/revocation to a transparency log with independent monitors; broadcast revocation via SSF. | An independent monitor verifies the log; a revocation reaches every AS and PDP inside the agreed window (tested); no personal data in the central log. |

FAAI itself is between phases 0–1 (requirements approved) and a pilot of central components with selected base services, which FITKO was commissioned to run, with timeline, costs, operator model and cost-benefit analysis due at the IT-Planungsrat's 52nd session ([B-2026/16-IT](https://www.it-planungsrat.de/beschluss/b-2026-16-it)). As of 7 Dec 2026, no pilot results are public.

## 9. Jurisdiction variants

The architecture keeps the jurisdiction-specific parts separate. Replace them and keep everything else.

| Swap-in point | Germany (reference) | EU | United States |
|---|---|---|---|
| Natural-person identity | BundID (ADR-015), eIDAS-connected | [eIDAS 2, Regulation (EU) 2024/1183](https://eur-lex.europa.eu/eli/reg/2024/1183/oj) and the EUDI Wallet; Germany set up federal/state wallet governance in [B-2026/36-IT](https://www.it-planungsrat.de/beschluss/b-2026-36-it) (25 Nov 2026) | [Login.gov](https://www.login.gov/); PIV/CAC for staff |
| Legal-person identity | MeinUnternehmenskonto (ADR-016) | national business registers; EU business wallet *(proposed, unconfirmed status)* | [SAM.gov](https://sam.gov) Unique Entity ID |
| Impact / tier axis | BSI protection need (normal / high / very high) | national method | [FIPS 199](https://csrc.nist.gov/pubs/fips/199/final) Low / Moderate / High (Low → `normal`; High → `high`; Moderate by worksheet) |
| Security baseline alignment | BSI IT-Grundschutz++ (named in B-2026/16-IT), TR-02102 | ENISA guidance; NIS2 obligations *(mapping not done)* | NIST SP 800-53, Zero Trust (SP 800-207, OMB M-22-09) |
| Steward | IT-Planungsrat, FITKO | Interoperable Europe Board *(possible steward; no decision)* | OMB/GSA with NIST *(no steward exists)* |
| Code home | [Open CoDE](https://gitlab.opencode.de) | [code.europa.eu](https://code.europa.eu/) | a GSA GitHub org *(suggestion)* |

**Others using FAPI.** These are regulated open-data ecosystems, not government-to-government federations, and the FAPI versions differ: [UK Open Banking](https://standards.openbanking.org.uk/) (FAPI 1.0 Advanced), [Australia's Consumer Data Right](https://consumerdatastandardsaustralia.github.io/standards/) (FAPI 1.0 Advanced, with phased obligations per its standards), and [Brazil Open Finance](https://openfinancebrasil.atlassian.net/wiki/spaces/OF/overview) (FAPI with OIDF certification). FAPI 2.0 migration plans in these ecosystems are *unconfirmed here*. Check with each regulator. Germany is the first case found where FAPI 2.0 is applied to **inter-administration machine-to-machine APIs**.

## 10. Checklist

Ids in brackets are [`profile.json`](./profile.json) requirements. Items without an id are organizational and have no profile requirement.

- [ ] Steward body and public decision repository exist; ADR format chosen.
- [ ] Every API classified into `normal` or `high`, and the classification recorded.
- [ ] All endpoints HTTPS only [TLS-1].
- [ ] No implicit grant, no password grant [GRANT-1, GRANT-2]; OpenAPI flows limited to code and client credentials [GRANT-3].
- [ ] AS publishes RFC 8414 metadata [AZ-META-1], with revocation and introspection [AZ-META-2].
- [ ] Every operation covered by OAuth security with named least-privilege scopes [SEC-1, SEC-2, SCOPE-1].
- [ ] PKCE supported [PKCE-1]; S256 required at `high` [PKCE-2].
- [ ] No `none` algorithm [ALG-1]; asymmetric only at `high`, `Ed25519` per RFC 9864 accepted [ALG-2]; `Ed25519` rather than deprecated `EdDSA` [ALG-3]; JWT access tokens per RFC 9068 [TOK-1].
- [ ] `high`: `private_key_jwt` or mTLS, no shared secrets [CAUTH-1, CAUTH-2].
- [ ] `high`: DPoP or mTLS-bound tokens only [SC-1]; `normal`: supported [SC-2].
- [ ] `high`: PAR required [PAR-1], `code` only [RESP-1], `iss` parameter [ISS-1].
- [ ] Resource servers publish RFC 9728 metadata, naming their authorization servers and never accepting tokens in the query string; SHOULD at `normal`, MUST at `high` with DPoP- or mTLS-bound tokens required [RS-META-1].
- [ ] Registry signs software statements with the client key inside; DCR enabled at every AS.
- [ ] Coarse-grained decisions externalized to a PDP over AuthZEN; PDP survives control-plane outage.
- [ ] Coarse permission changes and SSA lifecycle logged to a monitored transparency log; no personal data in it.
- [ ] Revocation events broadcast over SSF and honored within the agreed window.
- [ ] Attacker model published per tier; each requirement traces to a threat.
- [ ] Layer-1 lint in CI against the ruleset for the API's declared tier (`-normal` / `-high`); OIDF conformance run before go-live; negative tests in place.
- [ ] Conformance declared in an onboarding descriptor or APIs.json (`securityProfile.conformsTo`).

## 11. What Germany has not solved yet

Not criticism, just the open edges of a project still underway, each with its source:

- **Policy language.** DMN vs OPA/Rego vs Cedar is still open. Sopra Steria's consultation feedback (in the context of BMDS architecture work) calls it a fundamental interoperability question, because policy replication depends on it ([issue #114](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/work_items/114)). The blueprint's [Rego example](./examples/pdp-policy.rego) is only a placeholder.
- **API lifecycle and catalog.** The same feedback notes that there are no binding statements on design-first, versioning, deprecation, or an OpenAPI 3.1 requirement. On the public side, Germany's best-known federal API catalog, [bund.dev](https://bund.dev), is run by volunteers. Germany is standardizing *who may call* before *what can be called*. API Commons' suggestion: pair the profile with a machine-readable catalog (APIs.json + OpenAPI + RFC 9728 + onboarding descriptors).
- **Binding status and conformance testing.** These are with the FIT-AB project group, due at the 52nd session. Nothing has been published on certification versus self-attestation.
- **Agency staff.** ADR-019 (reworded 28 Aug 2026) puts administrative customers acting through online services first. Agency staff come later, and the project defines **no federal identity provider for now**. Munich's IT department questioned using BundID for organization staff ([issue #102](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/work_items/102), open).
- **Crypto currency.** Updates from Ed25519 to RFC 9864 and the TR-02102 post-quantum timeline are proposed but not merged ([issue #139](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/work_items/139)).
- **AI agents.** No FAAI document addresses agents as a client class. The blueprint treats them as confidential clients at `high` (see the worksheet). That is API Commons' position, not FAAI's.
- **Roadmap.** The high-level roadmap chapter of the target architecture was a placeholder when last read.

## 12. Credits and sources

All of the architecture here is the work of the FAAI team at **FITKO** and its partners: **Alexander Hoose** (FITKO, accountable project owner and lead architect), **Roland Baum** (umbrella.associates, authorization architecture; also active in the OpenID AuthZEN working group), the state of **Saxony-Anhalt**, and everyone who commented in the public consultation. Steering: the **IT-Planungsrat**.

- FAAI on Open CoDE: <https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur>
- IT-Planungsrat decision B-2026/16-IT: <https://www.it-planungsrat.de/beschluss/b-2026-16-it>, with the [long-form](https://www.it-planungsrat.de/fileadmin/beschluesse/2026/Beschluss_2026_16_API-Autorisierungsinfrastruktur_Langfassung_Zielarchitektur.pdf) and [short-form](https://www.it-planungsrat.de/fileadmin/beschluesse/2026/Beschluss_2026_16_API-Autorisierungsinfrastruktur_Kurzfassung_Zielarchitektur.pdf) target architecture and [glossary](https://www.it-planungsrat.de/fileadmin/beschluesse/2026/Beschluss_2026_16_API-Autorisierungsinfrastruktur_Glossar.pdf)
- Talks: c't Public IT, "FAPI 2.0/OAuth2 in der föderalen Verwaltung" (29 Oct 2026, [pretalx](https://pretalx.com/public-it/talk/9BKEKY/)); Nordic APIs Summit, "Register Once, Integrate Everywhere" ([session](https://nordicapis.com/sessions/register-once-integrate-everywhere-fapi-2-0-and-a-federated-authorization-foundation-for-public-sector-apis/)); API Days Munich and apidays Paris.

API Commons' contribution is the generalization: the [profile](./README.md), [`profile.json`](./profile.json), the [Spectral ruleset](https://github.com/api-commons/spectral-api-authorization-ruleset), the [onboarding descriptor](https://github.com/api-commons/api-onboarding), this blueprint and its examples. Corrections are welcome as issues on [api-commons/api-authorization](https://github.com/api-commons/api-authorization/issues). If FITKO or the FAAI team want anything here changed, that takes priority.

License: as for the rest of this repository, artifacts are CC BY-NC-SA 4.0. FAAI's own material is under its own license on Open CoDE.
