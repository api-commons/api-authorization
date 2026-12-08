# Attacker Model and Safeguard Catalog Template

*Illustrative template.* FAAI derives each security profile from a published attacker model instead of asserting requirements: the [BCP Attacker Model](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Vorgaben/BCP_Attacker_Model.md) for the normal tier (from RFC 9700) and the [FAPI Attacker Model](https://gitlab.opencode.de/sachsen-anhalt/mid/foederale-api-autorisierungsinfrastruktur/-/blob/main/Vorgaben/FAPI_Attacker_Model.md) for high and very high (from the [OpenID FAPI 2.0 Attacker Model](https://openid.net/specs/fapi-attacker-model-2_0-final.html)). Start from those two documents. Use this template only for what your jurisdiction adds: local networks, local PKI, insider scenarios, AI agents.

## 1. Scope and assumptions

| Field | Value |
|---|---|
| Tier this model supports | `normal` / `high` |
| Base model inherited | RFC 9700 §3 / FAPI 2.0 Attacker Model |
| Trust assumptions (what you assume is NOT compromised) | e.g. the registry's signing key; the AS's TLS key |
| Out of scope | e.g. compromised end-user devices |

FAAI principle 15: **trust is based on protocols and processes, not institutions.** Write insider and operator attackers into the model, including the central operator.

## 2. Attackers

| Id | Attacker | Capabilities | Inherited from |
|---|---|---|---|
| A1 | Web attacker | Sends requests, runs a malicious site, registers its own client | RFC 9700 / FAPI |
| A2 | Network attacker | Reads and changes traffic where TLS is absent or broken | RFC 9700 / FAPI |
| A3 | Token-leaking attacker | Obtains access tokens from logs, proxies or the resource server | FAPI (leakage of tokens at resource) |
| A4 | Compromised client key | Holds a client's private key | FAPI §key compromise |
| A5 | Malicious insider at the central operator | Can change central configuration or permissions | Local (FAAI principle 15) |
| A6 | Autonomous agent acting outside its mandate | Holds valid credentials, chooses actions at machine speed | Local (agents) |
| A7 | <your addition> | | |

## 3. Security goals

| Id | Goal |
|---|---|
| G1 | Only the registered client can use a token issued to it (sender-constraining). |
| G2 | A client cannot obtain more than the permissions granted to it. |
| G3 | Changes to coarse-grained permissions are detectable by every participant. |
| G4 | Revocation reaches every authorization server and PDP within <N> minutes. |
| G5 | <your addition> |

## 4. Safeguard catalog

| Threat (attacker → goal) | Safeguard | Standard | Profile id | Residual risk |
|---|---|---|---|---|
| A3 → G1: replay of a leaked token | DPoP-bound tokens; RS checks `cnf.jkt` | RFC 9449 | SC-1 | proof replay within the nonce/iat window |
| A1 → G2: authorization request tampering | PAR with client authentication | RFC 9126 | PAR-1 | — |
| A1 → G2: code injection | PKCE S256 | RFC 7636 | PKCE-2 | — |
| A1 → G2: mix-up | `iss` in authorization response | RFC 9207 | ISS-1 | — |
| A4 → G1: stolen client key | Key in signed SSA; rotation by new SSA; revocation event | RFC 7591, SSF | — | window until revocation is processed |
| A5 → G3: silent permission change | Transparency log, gossip of signed tree heads | Trillian/Tessera; RFC 9162 concepts | — | collusion of log operator and all monitors |
| A6 → G2: agent exceeds mandate | Narrow scopes per tool; PDP evaluation per call | AuthZEN | SCOPE-1 | policy quality |

## 5. Traceability

Each requirement in your tier's profile should cite at least one row above; each row should cite at least one requirement. Requirements without a threat are bureaucracy. Threats without a requirement are risk that has not been accepted in writing.
