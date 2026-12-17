---
status: accepted
date: 2026-12-17
read_if:
  - changing kvx principal set or the store's principal format
  - choosing which principal serves apps that name no identity
refs:
  - src/Kvx.Server/Storage/SecretRepository.cs#SetPrincipal
  - src/Kvx.Server/Storage/StoreDocument.cs#StoreDocument
  - src/Kvx.Server/Cli/PrincipalCommand.cs
---

# D-AVFTKLPOKJZIKAS4 The default principal is explicit; a legacy single principal loads as the default; set keeps aliases and the default mark

## Context
With several principals stored, Kvx:Passthrough=ServicePrincipal needs one to serve apps that name no identity, and stores from the single-principal release hold one principal in a field of their own.

## Decision
The default principal is marked explicitly with `kvx principal set … --default`. A store's legacy single principal loads as the default. `set` without `--for` or `--default` keeps the stored aliases and default mark.

## Why
- **Explicit:** guessing a default (the first or the only one) would change silently which identity unnamed apps get when a principal is added or cleared.
- **Legacy as default:** the single-principal release served every request with that principal, so loading it as the default keeps those stores behaving as before.
- **Kept on set:** rotating a secret is then the same command without the extras, and cannot drop an alias by accident.

## Consequences
- With principal passthrough and no default, apps that name no identity get an error; `kvx principal show` and `kvx doctor` say so.
