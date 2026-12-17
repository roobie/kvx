---
date: 2026-12-17
read_if:
  - an app under kvx run gets an unexpected identity
  - changing which variables kvx run keeps or strips
refs:
  - src/Kvx.Server/Auth/IdentityEndpoint.cs#Token
  - README.md
---

# L-JM5WYAVMYJPIEMXN DefaultAzureCredential's managed-identity leg sends AZURE_CLIENT_ID as client_id; a bare ManagedIdentityCredential sends none

## Observation
When EnvironmentCredential is unavailable, DefaultAzureCredential's ManagedIdentityCredential leg is built with AZURE_CLIENT_ID and sends it as client_id. A `new ManagedIdentityCredential()` with no argument sends none. Read from source on 2026-10-26.

## Why it matters
Under `kvx run`, which strips AZURE_CLIENT_SECRET, a DefaultAzureCredential app asks kvx for the principal named by AZURE_CLIENT_ID, while an app with an explicit bare ManagedIdentityCredential gets Kvx:Passthrough's identity whatever AZURE_CLIENT_ID says.
