---
status: accepted
date: 2026-12-17
read_if:
  - changing what the identity endpoint does for other resources
  - adding a credential type or changing how principals are chosen
  - reviewing kvx's security boundary
refs:
  - src/Kvx.Server/Auth/IdentityEndpoint.cs#Token
  - src/Kvx.Server/Storage/SecretRepository.cs#FindPrincipal
  - src/Kvx.Server/Auth/PrincipalCredentials.cs#PrincipalCredentials
  - README.md
supersedes:
  - D-WHMYBXHZAGDFWJNC
---

# D-YQNU27NECDA7WWNP An app picks its service principal by client_id; an unknown one is refused in every mode

## Context
An app that runs as its own service principal or user-assigned managed identity in production names that identity with AZURE_CLIENT_ID. D-WHMYBXHZAGDFWJNC allowed one principal per kvx and ignored the name, so every app got the same passthrough. `kvx run` keeps AZURE_CLIENT_ID and strips AZURE_CLIENT_SECRET (D-IJMXLBG5U3LFTH62), so DefaultAzureCredential's managed-identity leg sends it to kvx as client_id. BR chose the rules below on 2026-10-26.

## Decision
kvx holds several service principals in its sealed store. A token request with a client_id gets the principal whose own client id or `--for` alias matches it, for any resource except kvx's own, in every Kvx:Passthrough mode. An unknown client_id is refused with 400 naming it and the `kvx principal set` that would serve it. Requests with no client_id go by Kvx:Passthrough exactly as before.

## Why
- **Production's code and configuration:** an alias lets the app keep production's AZURE_CLIENT_ID, for example a managed identity's client id, while kvx signs in as a dev principal.
- **No fallback:** a request that named an identity never gets the developer. A credential chain moves on when a credential is unavailable, so a fallback would quietly turn a missing principal into the developer, the very thing naming an identity avoids. A loud failure is better.
- **Sealed store:** each secret is encrypted under the vault key, never returned by any API, and outside config and env, which leak into files, history and child processes.
- BR runs it on Linux and Windows hosts (2026-12-17).

## Consequences
- A shell left with AZURE_CLIENT_ID and no matching principal now gets 400 for non-Key Vault resources instead of the developer's passthrough.
- Each stored principal is a long-lived credential on the dev machine; the README's least-privilege and short-expiry advice applies to each.
