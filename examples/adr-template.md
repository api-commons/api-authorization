# ADR-NNN: <short title of the decision>

*Template in **MADR 4.0.0** format, the format FAAI chose in [ADR-000](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Architekturentscheidungen/ADR-000-Vorlage_ADR.md). The headings follow FAAI's ADRs (translated). The seeded backlog at the bottom lists the questions FAAI answered in public, so another government can start from FAAI's answer and record where it differs.*

> **Status:** proposed | discussed | accepted | superseded by ADR-NNN · **Date:** YYYY-MM-DD · **Re-evaluation gate:** <date or trigger, if any>

## Context and problem statement

<What forces this decision? One central question, in a quote block.>

> **<The question this ADR answers?>**

## Decision drivers

- <driver, e.g. interoperability with the OAuth/OIDC ecosystem>
- <driver, e.g. operating cost, sovereignty, no new attack surface>

## Considered options

- Option 1: <name>
- Option 2: <name>
- Option 3: <name>

## Pros and cons of the options

### Option 1: <name>
- good, because …
- neutral, because …
- bad, because …

### Option 2: <name>
- good, because …
- bad, because …

## Decision

Chosen option: **Option N: <name>**, because <reasons tied to the drivers>.

## Consequences

- <what changes for API providers, clients, operators>
- <what is now ruled out, what stays open>

## Relationship to the reference (FAAI)

- FAAI decision: <ADR number and chosen option, with link>
- Same / differs because: <local reason: PKI readiness, law, existing identity system>

## Links

- Attacker model entries addressed: <ids from attacker-model-template.md>
- Profile requirements affected: <profile.json ids, e.g. CAUTH-1, SC-1>

---

## Seeded backlog: FAAI's 23 questions and its answers

Record your own answer to each. Links point to FAAI's ADR folder on Open CoDE: <https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/tree/main/Architekturentscheidungen>.

| ADR | Question | FAAI's answer | Profile ids |
|---|---|---|---|
| 000 | How are decisions recorded? | MADR 4.0.0 | — |
| 001 | Which authorization standard? | OAuth 2.0 with a qualified FAPI 2.0 profile | GRANT-1..3, RESP-1 |
| 002 | How do clients authenticate? | `private_key_jwt` (over mTLS) | CAUTH-1, CAUTH-2 |
| 003 | How are tokens sender-constrained? | DPoP | SC-1, SC-2 |
| 004 | How are client public keys trusted? | Key inside a signed software statement | — |
| 005 | Central or decentral authorization check? | Left to the domain federation (Fachverbund) | — |
| 006 | How are links between central components secured? | mTLS with a limited PKI | TLS-1 |
| 007 | How are uniformly provided decentral components secured? | The same OAuth/FAPI profile ("eat your own dog food") | — |
| 008 | Permission architecture? | Coarse-grained central, fine-grained in the domains | SCOPE-1 |
| 009 | Model for central rule administration? | ReBAC | — |
| 010 | Model for platform permissions? | Rule-based, attribute-driven, distributed | — |
| 011 | Must permissions be externalized to a PDP? | Uniform PDP mandatory where externalization is possible | — |
| 012 | How is a coarse-grained permission checked? | Signed token (identifier) plus PDP | TOK-1 |
| 013 | How is a fine-grained permission checked? | Domain decides; PEP/PDP + AuthZEN recommended | — |
| 014 | Who owns coarse-grained permissions? | The organization | — |
| 015 | Which system identifies natural persons? | BundID (eIDAS-connected) | — |
| 016 | Which system identifies legal persons? | MeinUnternehmenskonto | — |
| 017 | How is illegitimate change to coarse permissions caught? | Transparency log | — |
| 018 | What must decentral base-service components meet? | Selected components only | — |
| 019 | Who is the first target group? | Administrative customers acting through online services; agency staff later (reworded 28 Aug 2026) | — |
| 020 | Personal data in the transparency log? | None centrally; only in local audit logs | — |
| 021 | Transparency log implementation? | Google Trillian / Tessera (re-evaluation gate) | — |
| 022 | Event data format and interface? | Shared Signals Framework + Security Event Tokens (re-evaluation gate) | — |
| 023 | How do PDPs stay in sync? | Selective polling incl. long polling (OPA-bundle style) | — |
