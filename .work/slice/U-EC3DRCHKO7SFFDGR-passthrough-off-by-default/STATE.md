---
phase: finalize
parent: U-EEYVGWIWPQYCXCEU
owner:
  - BR
  - claude
created: 2026-12-17
success_criteria:
  - 'the shipped settings leave Kvx:Passthrough empty: a kvx started with them answers a request naming no identity for a non-kvx resource with 400, and kvx''s own resource still gets kvx''s token (test that loads the shipped appsettings.json, no upstream override)'
  - Kvx:Passthrough=AzureCli (or the other login names) still passes unnamed requests through to the developer's login, and ServicePrincipal with a --default principal still serves them (tests)
  - the 400 for an unnamed request says how to opt in (--Kvx:Passthrough=… or Kvx__Passthrough) or name an identity with AZURE_CLIENT_ID; no error message claims unsetting AZURE_CLIENT_ID gets passthrough when passthrough is off (tests)
  - the serving kvx reports its passthrough mode (off, developer login, service principal); kvx principal show and kvx doctor state it (tests)
  - README, docs/passthrough.md, get-started, troubleshoot, aspire and kvx help passthrough describe off as the default, the env var as the durable opt-in, and Aspire's Settings opt-in and its reuse caveat; HelpTests pass
---

# slice/passthrough-off-by-default

## Purpose
Least privilege: an app that names no identity reaches Azure services other than Key Vault only when the developer opted in, so a dev workload never silently acts as the developer.

## Scope
In: ship `Kvx:Passthrough` empty, so token requests for non-kvx resources that name no identity are refused unless the owner opts in; opting in keeps today's syntax (`Kvx:Passthrough=AzureCli` …); a test on the shipped settings; error messages that say how to opt in; the serving kvx reports its passthrough mode, and `kvx principal show` and `kvx doctor` state it; docs and help text, including the environment variable as the opt-in that survives `dotnet tool update`.
Out: a per-user config file (after 1.0); clearing the default mark without re-creating the principal (B-CAYHISNX25PLP2RP); detecting a reused kvx in a different mode beyond what doctor reports.

## Context & constraints
- BR, 2026-12-17: fail closed by default for requests without a client_id; developer-login fallback only as an opt-in; for least privilege.
- BR, 2026-12-17: keep `Kvx:Passthrough=ServicePrincipal` with a `--default` principal serving unnamed requests. Clearing the mark today means re-creating the principal without `--default`.
- Reuse `Kvx:Passthrough`; no separate boolean (it would allow contradictory combinations). Reviewed by a Sonnet subagent 2026-12-17: go with changes, folded in here.
- Before the 1.0.0 tag (config stability); same release note as B-AQ4XZ5VFLHR6U3DT. Supersedes D-BGGXSS3A5S3YOP24's "on by default". Present it as accident prevention, not a security boundary: same-user processes can run `az` themselves.
- `appsettings.json` lives in the tool's install folder (KvxApp.cs ContentRootPath) and `dotnet tool update` overwrites it; `Kvx__Passthrough` is the durable opt-in.
- Test hosts inject FakeLogin.Upstream regardless of config (KvxHost, LiveKvx), so only a test reading the shipped settings shows the default.
- Client commands learn server state from the serving kvx (D-7FE3TXQRH3WS4KTE).

## Next
- All five criteria hold. Finalize on BR's go: harvest the decision superseding D-BGGXSS3A5S3YOP24, fold the release note into B-AQ4XZ5VFLHR6U3DT, the learning, then close.

## Evidence
<!-- Proof against success_criteria: test runs, commits, measurements. -->
- Full suite 111/111 (103 baseline + 8 new).
- Criterion 1 (shipped default off): `IdentityTests.With_the_shipped_settings_unnamed_requests_for_other_resources_are_400_and_kvx_keeps_its_own_token` (host re-registers `Upstream.Create` last through `KvxHost.ShippedPassthrough`); the existing off test now asserts the opt-in hint.
- Criterion 2 (opt-ins): `IdentityTests.Each_login_name_opts_in_to_login_passthrough_and_empty_is_off`, `Other_resources_pass_through_to_the_developer_login` (FakeLogin), `PrincipalTests.Other_resources_get_the_stored_principals_token_and_kvx_keeps_its_own`, `With_principal_passthrough_a_named_principal_wins_over_the_default`.
- Criterion 3 (messages): `IdentityTests.With_passthrough_off_other_resources_are_400_with_a_reason`; `PrincipalTests.An_unknown_client_id_is_400_naming_it_and_never_falls_back` (Off, Login, ServicePrincipal).
- Criterion 4 (mode reported): `PrincipalTests.The_serving_kvx_says_its_passthrough_mode`, `The_mode_is_a_string_in_the_principal_json`, `PassthroughModeCliTests` (show and doctor in each mode, and no passthrough line without a serving kvx).
- Criterion 5 (docs): README, docs/passthrough.md, get-started, troubleshoot, aspire edited; `HelpTests` pass.
- Lead verified 2026-12-17: reviewed the diff, reran the full suite in the coder's worktree with no ambient Kvx__Passthrough: 111/111; fixed doctor's ServicePrincipal mode line (4c20be4), 111/111 again; fast-forwarded main.

## Harvest
<!-- Candidates found along the way. Finalize promotes or drops every unchecked item:
     - [ ] decision: …   → record decision
     - [ ] learning: …   → record learning
     - [ ] backlog: …    → record backlog
     - [ ] process: …    → retrospective (change the process, or drop it)
-->
- [x] decision: unnamed requests fail closed by default; developer-login passthrough is an opt-in through Kvx:Passthrough (supersedes D-BGGXSS3A5S3YOP24; restate its no-added-reach and explicit-list reasons) → D-UV32U2AM7JUMX44U
- [x] backlog: release note for the new default, with B-AQ4XZ5VFLHR6U3DT → folded into B-AQ4XZ5VFLHR6U3DT
- [x] learning: the shipped-default test reads the real appsettings.json, so an ambient Kvx__Passthrough in the environment changes its result → L-J545J6WH77PCQTKP

## Log
- 2026-12-17 initialized
- 2026-12-17 phase initialize → execute
- 2026-12-17 coder brief reviewed by a Fable subagent: two factual fixes (help guide is the embedded doc; a later DI registration already overrides FakeLogin), mode API shape, doctor/show behaviour, asserted message substrings and missing doc lines folded in; its claim that dp trailers does not exist was wrong
- 2026-12-17 baseline on main with .NET 10.0.405 from mise.local.toml (BR chose mise): 103/103
- 2026-12-17 coder: worktree branch started at a stale base (0440c05); fast-forwarded to main 040e1b6 before work
- 2026-12-17 coder: implemented off by default, PassthroughMode on Upstream and /kvx/principal, show/doctor wording, tests and docs; 111/111
- 2026-12-17 integrated onto main (7b18499, ad0aa15, 4c20be4); coder worktree and branch removed
- 2026-12-17 phase execute → finalize
