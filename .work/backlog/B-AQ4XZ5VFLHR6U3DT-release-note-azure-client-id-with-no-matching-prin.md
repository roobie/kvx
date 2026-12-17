---
created: 2026-12-17
---

# B-AQ4XZ5VFLHR6U3DT Release note: identity behaviour changes in 1.0.0 (unknown AZURE_CLIENT_ID refused; passthrough off by default)

## Why
Developers upgrading from a pre-1.0 build will see apps that used to reach other Azure services as them start getting 400s. Without a note, that looks like a regression.

## Done-when
- The 1.0.0 release note says that an AZURE_CLIENT_ID with no matching principal gets 400 instead of the developer's passthrough (D-YQNU27NECDA7WWNP).
- It says that passthrough is off by default, so apps naming no identity reach only Key Vault until the developer opts in with `Kvx__Passthrough=AzureCli` or `--Kvx:Passthrough=…` (D-UV32U2AM7JUMX44U), and that this prevents accidents rather than being a security boundary.

## Notes
- From slice/per-app-principal (U-PEPFZ7IO6GKWIV4F), D-YQNU27NECDA7WWNP: a shell left with AZURE_CLIENT_ID and no matching principal now gets 400 for non-Key Vault resources instead of the developer's passthrough. Flag it in the 1.0.0 release note (milestone v1-nuget).
