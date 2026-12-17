---
status: accepted
date: 2026-12-17
read_if:
  - accepting mi_res_id, object_id or another identity selector on the identity endpoint
refs:
  - src/Kvx.Server/Auth/IdentityEndpoint.cs#Token
---

# D-NJSS4ZJGFHDEAXQT Only client_id selects a principal; resource ids and object ids are refused

## Context
The App Service managed-identity protocol lets an app name its identity by client_id, mi_res_id or object_id, with clientid, msi_res_id and principal_id spellings also in use.

## Decision
Only client_id (or clientid) selects a principal. A request naming mi_res_id, msi_res_id, object_id or principal_id is refused with a message asking for the client id.

## Why
kvx stores principals by client id and alias only; it has no Azure resource ids or object ids to match them against. Ignoring those parameters would serve a request with an identity it did not ask for.

## Consequences
An app configured with a resource id or object id must switch to the client id to use kvx.
