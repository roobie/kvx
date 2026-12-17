---
date: 2026-12-17
read_if:
  - a passthrough test fails on one machine only
refs:
  - tests/Kvx.Tests/KvxHost.cs#ShippedPassthrough
  - tests/Kvx.Tests/IdentityTests.cs
---

# L-J545J6WH77PCQTKP The shipped-default passthrough test reads the real appsettings.json, so an ambient Kvx__Passthrough changes its result

## Observation
The test hosts register a fake developer login whatever the config says. The shipped-default test therefore re-registers `Upstream.Create` last, so the real `appsettings.json` decides. Environment variables override that file, so a `Kvx__Passthrough` set in the shell or CI changes the test's result.

## Why it matters
If that test fails on one machine only, look for an ambient `Kvx__Passthrough` before suspecting the code.
