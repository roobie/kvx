---
created: 2026-12-17
---

# B-CAYHISNX25PLP2RP Clear the default mark from a service principal without re-creating it

## Why
The default principal can be unmarked today only by clearing the principal and setting it again without `--default`, which means re-entering its secret and its `--for` aliases. A way to remove only the mark fits least privilege. Not urgent; BR wants it thought through properly (2026-12-17).

## Done-when
<!-- Optional. Write one observable outcome per line, starting each with "- ". -->

## Notes
Open design: a `--no-default` on `set` that needs no secret, or a separate subcommand. `set` without `--default` keeps the mark on purpose (D-AVFTKLPOKJZIKAS4), so the command must not change that rotation rule.
