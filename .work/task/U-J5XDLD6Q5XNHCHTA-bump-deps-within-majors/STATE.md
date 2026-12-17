---
phase: execute
parent: U-EEYVGWIWPQYCXCEU
owner:
  - BR
  - claude
created: 2026-12-17
success_criteria:
  - 'every package reference is at its latest release within its current major: Aspire 13.6.5 (packages and the sample''s AppHost SDK), Microsoft.* 10.0.16, Azure.Security.KeyVault.Secrets 4.12.0, test tooling patches; dotnet list package --outdated --highest-minor lists nothing'
  - restore and pack report no NU1901-NU1904 vulnerability warnings
  - the full suite passes locally and on the 3-OS CI matrix
---

# task/bump-deps-within-majors

## Purpose
TODO: why this unit exists, in one or two sentences.

## Scope
In: TODO
Out: TODO

## Context & constraints
TODO: what is already true, what must stay true, resources available.

### Origin
Promoted from backlog: B-WCN6DC2V64XRDKLL Bump Kvx.Aspire.Hosting's Aspire dependency past the GHSA-f7vh-h5g3-7jrh advisory

### Why
`dotnet pack` of Kvx.Aspire.Hosting warns NU1903: `Aspire.Hosting` 13.6.3, pulled by `Aspire.Hosting.Azure.KeyVault` 13.6.3, has a high-severity advisory (GHSA-f7vh-h5g3-7jrh). The package's dependency is a minimum, so consumers resolving a newer Aspire are unaffected, but 1.0.0 should not advertise a vulnerable floor. 1.0.0-alpha.1 already shipped with it (2026-11-11).

### Notes
- Bump in src/Kvx.Aspire.Hosting/Kvx.Aspire.Hosting.csproj to the first Aspire release that fixes the advisory, and re-run the Aspire tests (Aspire.Hosting.Testing) on all three OSes.
- Belongs before milestone v1-nuget's 1.0.0 tag (U-EEYVGWIWPQYCXCEU).


## Next
- Push and see the 3-OS CI matrix pass, then finalize.

## Evidence
<!-- Proof against success_criteria: test runs, commits, measurements. -->
- 1: all references bumped (Aspire 13.6.5 incl. the AppHost SDK, Microsoft.* 10.0.16, Azure.Security.KeyVault.Secrets 4.12.0, TimeProvider.Testing 10.11.1, Test.Sdk 17.14.2, xunit runner 3.1.5; coverlet 6.0.4, xunit 2.9.3 and Azure.Identity 1.21.0 already latest in major); dotnet list package --outdated --highest-minor lists nothing.
- 2: dotnet list package --vulnerable --include-transitive: no vulnerable packages in any project; restore, test and pack of both packages print no NU190x warning (GHSA-f7vh-h5g3-7jrh and GHSA-4g86-54fm-h9h8 both fixed in Aspire 13.6.5).
- 3 (local): 111/111 on Linux. CI matrix pending a push.

## Harvest
<!-- Candidates found along the way. Finalize promotes or drops every unchecked item:
     - [ ] decision: …   → record decision
     - [ ] learning: …   → record learning
     - [ ] backlog: …    → record backlog
     - [ ] process: …    → retrospective (change the process, or drop it)
-->

## Log
- 2026-12-17 initialized
- 2026-12-17 phase initialize → execute
- 2026-12-17 BR chose bumps within majors; Aspire 17, Microsoft.* 11 and the test tooling majors stay out
