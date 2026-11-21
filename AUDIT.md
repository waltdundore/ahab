# AUDIT.md — append-only ledger of change entries

One entry per completed task, newest at the bottom. **Append-only**: never edit, reorder, or
delete an existing line; correct a mistake with a new entry. Every entry names its commit, the
writer host, the evidence actually observed, and what was **not** verified. Nothing in this file
is a green gate unless the named check was run and is quoted.

Entry format:

```
## <commit-date> · <task>
- Commit: `<sha>` (<branch>) — writer host: `<host>`
- Evidence: <what was measured, with the command or file:line that shows it>
- Not run: <checks that were skipped — full suites, live converge>
- Status: local-only, not pushed, pending dev validation
```

## 2026-11-18 · Prune 9 dead satellite Makefiles
- Commit: `3cbeafd` (`chore/prune-dead-makefiles`) — writer host: `gx10-741d`
- Evidence: `git show --stat 3cbeafd` → 9 files changed, 888 deletions, 0 insertions; every
  removed file is a Makefile copy under `config/`, `docs/archive/`, `inventory/`
  (`Makefile`, `Makefile.client`, `Makefile.backup`, `Makefile.new`). The root `Makefile` is
  untouched, so `make help` stays the only target inventory.
- Not run: no check that a target unique to a removed satellite is still cited somewhere
  (no `make test-refs`, no full suite, no VM run).
- Status: local-only, not pushed, pending dev validation

## 2026-11-19 · Make `.test-status` a build-time side effect; drop phantom targets from docs
- Commit: `3b5adc7` (`chore/prune-dead-makefiles`) — writer host: `gx10-741d`
- Evidence: `git show --stat 3b5adc7` touches `Makefile` (+34/-10 region) and the tracked docs
  (`ABOUT.md`, `BRANCHING_STRATEGY.md`, `DEVELOPMENT_RULES.md`). `.test-status` is now written by
  the test run rather than committed as a hand-maintained claim. The "36 phantom doc targets"
  count is the commit's own claim; it was not re-enumerated when this entry was written.
- Not run: `make test` / `make test-workstation`, any in-VM suite.
- Status: local-only, not pushed, pending dev validation

## 2026-11-19 · Shrink auto-loaded agent rules to essentials
- Commit: `f975607` (`chore/prune-dead-makefiles`) — writer host: `gx10-741d`
- Evidence: `wc -w AGENTS.md` → 345 words (was 1067); `git show --stat f975607` shows the deleted
  rules landed in `docs/SECURITY_MODEL.md` and `docs/STANDARDS.md` rather than being dropped.
- Not run: nothing beyond the word count and the diff was re-verified here.
- Status: local-only, not pushed, pending dev validation

## 2026-11-19 · Split `promote-to-prod.sh` under the 200-line script gate
- Commit: `d23d9d1` (`chore/prune-dead-makefiles`) — writer host: `gx10-741d`
- Evidence: `wc -l scripts/promote-to-prod.sh` → 104 (was 354); logic moved to three sourced libs,
  `scripts/lib/promote-prod-{apply,common,gates}.sh` (137 + 113 + 86 lines), each under the 200-line
  rule reported by `scripts/lib/audit-common.sh:410` and `scripts/lib/security-validation-common.sh:320`.
  The attribution "CI failing every push since 2026-09-28" came from the work order; no CI run was
  re-executed here.
- Not run: the promotion script end-to-end (no `--push`, no real promotion), the security-standards
  check, any full suite.
- Status: local-only, not pushed, pending dev validation
