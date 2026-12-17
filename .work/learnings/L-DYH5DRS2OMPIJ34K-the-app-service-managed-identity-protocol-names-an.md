---
date: 2026-12-17
read_if:
  - parsing identity parameters on the identity endpoint
refs:
  - src/Kvx.Server/Auth/IdentityEndpoint.cs#Token
---

# L-DYH5DRS2OMPIJ34K The App Service managed-identity protocol names an identity by client_id, mi_res_id or object_id, in several spellings

## Observation
MSAL's App Service managed-identity source (api-version 2019-08-01) names the identity with client_id, mi_res_id or object_id. Other clients and docs also use the spellings clientid and msi_res_id, and principal_id appears as well. Read from source on 2026-10-26.

## Why it matters
An identity endpoint that recognizes only one spelling would quietly ignore an identity an app named, and answer with the wrong one. kvx's endpoint accepts both client id spellings and refuses the others (see the decision on selection by client_id).
