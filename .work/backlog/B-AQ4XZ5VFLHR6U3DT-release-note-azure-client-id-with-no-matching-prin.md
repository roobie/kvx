---
created: 2026-12-17
---

# B-AQ4XZ5VFLHR6U3DT Release note: AZURE_CLIENT_ID with no matching principal now gets 400 instead of the developer's passthrough

## Why
TODO: the need or problem, and who has it.

## Done-when
<!-- Optional. Write one observable outcome per line, starting each with "- ". -->

## Notes
- From slice/per-app-principal (U-PEPFZ7IO6GKWIV4F), D-YQNU27NECDA7WWNP: a shell left with AZURE_CLIENT_ID and no matching principal now gets 400 for non-Key Vault resources instead of the developer's passthrough. Flag it in the 1.0.0 release note (milestone v1-nuget).
