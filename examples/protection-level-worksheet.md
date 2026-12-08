# Protection-Level Classification Worksheet

*Illustrative template.* Use it to place one API into the profile's `normal` or `high` tier. It mirrors the German approach, where the tier follows the **Schutzbedarf** (protection need) of the data and functions behind the API: [Schutzbedarf Normal](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Vorgaben/Schutzbedarf_normal.md) (built on RFC 9700) and [Schutzbedarf Hoch und Sehr Hoch](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Vorgaben/Schutzbedarf_hoch_und_sehr_hoch.md) (derived from FAPI 2.0). FAAI does **not** publish a classification questionnaire: Germany determines protection need through the BSI IT-Grundschutz method, and the IT-Planungsrat asked for the requirements to be aligned with BSI IT-Grundschutz++ ([B-2026/16-IT](https://www.it-planungsrat.de/beschluss/b-2026-16-it)). The questions below are API Commons' generalization. Replace them with your jurisdiction's own method where one exists: FIPS 199 in the US, the protection-need categories of BSI 200-2 in Germany, or your national equivalent.

## 1. Identify the API

| Field | Value |
|---|---|
| API name and base URL | |
| Owning organization (the owner of its fine-grained permissions) | |
| Data classes served (personal, special-category, financial, register, public) | |
| Callers (online services, agency systems, private sector, AI agents) | |
| Jurisdiction's own impact rating, if one exists (e.g. FIPS 199 Low/Moderate/High) | |

## 2. Score the impact of a compromise

For each question, take the worst plausible outcome if an attacker obtained a valid token for this API, or if a legitimate client misused one.

| # | Question | Limited | Considerable | Serious or existential |
|---|---|---|---|---|
| 1 | Confidentiality: does the API return personal, special-category or secret data? | Public or aggregate | Personal data of individuals | Special-category, bulk personal, or classified |
| 2 | Integrity: can the API change records that other agencies rely on (registers, payments, decisions)? | No writes | Writes to own domain only | Writes to authoritative registers or money |
| 3 | Scale: how many people or organizations does one token reach? | One | Hundreds | Whole population or many agencies |
| 4 | Cross-boundary: does the token cross organizational or federal/state boundaries? | Same organization | Same level of government | Across levels or to the private sector |
| 5 | Autonomy: can the client act without a human in the loop (batch jobs, AI agents)? | Human approves each action | Scheduled jobs | Autonomous agents that choose actions |
| 6 | Legal or physical harm: could misuse injure a person's rights, safety or livelihood? | No | Reversible harm | Hard to reverse harm |

## 3. Decide

- **All answers "Limited"** → `normal` tier.
- **Any answer "Considerable"** → `normal` tier, but adopt the `high` sender-constraining requirement (SC-1) anyway. DPoP is cheap and removes the stolen-token class of attack.
- **Any answer "Serious or existential"**, or a jurisdiction rating of High → `high` tier.
- **Question 5 answered "Autonomous agents"** → `high` tier. Agents are confidential clients acting at machine speed, and that is the case FAPI 2.0's attacker model was written for.

Germany pairs "high" and "very high" in one profile. If your jurisdiction distinguishes "very high", treat it as `high` plus the additional measures your security authority requires (for Germany, see the BSI TR-02102 key-length and post-quantum guidance cited in the high profile, section 5.4.1).

## 4. Record

| Field | Value |
|---|---|
| Tier assigned (`normal` / `high`) | |
| Deciding question(s) | |
| `conformsTo` URL to declare | `https://apicommons.org/api-authorization/<tier>` |
| Decided by / date | |
| Re-classify when | data classes, callers or write paths change |

Record the decision as an ADR (see [`adr-template.md`](./adr-template.md)) so the classification is auditable.
