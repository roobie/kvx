---
status: accepted
date: 2026-12-17
read_if:
  - changing what the identity endpoint does for other resources
  - changing the shipped default of a setting
  - reviewing kvx's security boundary
refs:
  - src/Kvx.Server/appsettings.json
  - src/Kvx.Server/Auth/Upstream.cs#Upstream
  - src/Kvx.Server/Auth/IdentityEndpoint.cs#Token
  - docs/passthrough.md
supersedes:
  - D-BGGXSS3A5S3YOP24
---

# D-UV32U2AM7JUMX44U Requests that name no identity fail closed by default; login passthrough is an opt-in through Kvx:Passthrough

## Context
D-BGGXSS3A5S3YOP24 turned developer-login passthrough on by default, so apps on kvx could reach other Azure services with no code change. Apps that name their identity now get their own principal (D-YQNU27NECDA7WWNP), which removes the main reason to hand everyone else the developer's login silently. BR chose on 2026-12-17, for least privilege, to fail closed by default.

## Decision
The shipped `Kvx:Passthrough` is empty. A token request for a resource other than kvx's own that names no identity gets 400, saying how to opt in or how to name an identity. Developers opt in to their own login through the same setting (`AzureCli` and the other login names), or to a `--default` service principal with `ServicePrincipal`. The serving kvx reports its mode to `kvx principal show` and `kvx doctor`.

## Why
- **Least privilege:** a dev workload acts as the developer only when the developer asked for it, never by accident.
- **One setting:** `Kvx:Passthrough` already meant off when empty. A separate on/off flag would allow contradictory combinations and add one more thing to keep stable after 1.0.
- **Kept from D-BGGXSS3A5S3YOP24:** login passthrough adds no reach, because the caller needs the session token, which only the same user can read, and that user can run `az` directly. The upstream stays an explicit list rather than DefaultAzureCredential, so kvx never asks itself for a token.
- **Before 1.0.0:** a default is part of the configuration 1.x keeps stable.
- Reviewed by a Sonnet subagent on 2026-12-17; the coder brief by a Fable subagent.

## Consequences
- This prevents accidents; it is not a security boundary. The docs say so.
- Apps using other Azure services without AZURE_CLIENT_ID fail until the developer opts in. The 1.0.0 release note must say so (B-AQ4XZ5VFLHR6U3DT).
- `appsettings.json` sits in the tool's install folder and `dotnet tool update` overwrites it, so the `Kvx__Passthrough` environment variable is the opt-in that lasts.
- A kvx that is already serving, reused by an Aspire AppHost, keeps its own mode; `kvx doctor` shows it.
