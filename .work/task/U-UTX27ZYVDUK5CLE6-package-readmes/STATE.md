---
phase: execute
parent: U-EEYVGWIWPQYCXCEU
owner:
  - BR
  - claude
created: 2026-12-17
success_criteria:
  - 'kvx and Kvx.Aspire.Hosting each pack a terse readme (PackageReadmeFile): what it is, install, the smallest working use, the passthrough default, and absolute links to the guides; pack no longer warns about a missing readme'
  - both packages carry PackageProjectUrl alongside RepositoryUrl (milestone criterion 1)
---

# task/package-readmes

## Purpose
nuget.org shows each package's readme on its page; today both are bare and pack warns 'Readme missing'.

## Scope
In: TODO
Out: TODO

## Context & constraints
TODO: what is already true, what must stay true, resources available.


## Next
- BR reads the two readmes; then finalize.

## Evidence
<!-- Proof against success_criteria: test runs, commits, measurements. -->
- 1: src/Kvx.Server/README.md and src/Kvx.Aspire.Hosting/README.md packed at the package root as <readme>; pack of both prints no readme warning. Links are absolute to github main (nuget.org cannot follow relative links).
- 2: both nuspecs carry <projectUrl> and <repository … commit=…>. Suite 111/111.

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
