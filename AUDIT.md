# AUDIT — ahab — 2026-12-11

**What this is:** result of the Documentation Overhaul / B612 UI-UX / Four-Pillar Quality
Audit mission run 2026-12-11 (scout + oracle audit pass, read-only; zero code changes).
**TL;DR: the pointer-stub design is sound but its sha256 pins have rotted and shellcheck CI
is non-blocking — false assurance is the theme. 3 Medium, 5 Low; no Critical/High here.**
This root AUDIT.md is kept at operator request (2026-12-11); per docs-structure law, durable
dated records belong in `docs/audits/` — candidate move queued in batch A1.

## Scorecard (1–10; oracle scores; Compliance derived by orchestrator from finding density)

| Repo | Compliance | Elegance | Efficiency | DRY | Visual |
|---|---|---|---|---|---|
| dundore-homelab | 6 | 7 | 6 | 5 | 7 |
| **ahab** | 6 | 6 | 5 | 6 | 6 |
| dundore-dnscontrol | 2 | 7 | 5 | 7 | 7 |

## Findings — this repo (3 Medium / 5 Low)

| Severity | File:Line | Pillar | Rule violated | Remediation |
|---|---|---|---|---|
| Medium | docs/developer/DEVELOPMENT_RULES.md:4; BRANCHING_STRATEGY.md:4; DEVELOPMENT_RULES_ANSIBLE_CONTROL.md:4 | DRY | "identical copies rot into lies (D-65)"; pointer-integrity contract | sha256 pins stale: stubs pin 1b05eaf2…/c179cbda… vs actual canonical 5d134b61…/422924a9… (shasum verified). Re-pin or drop hashes (pointer-only is the repo's own law); if dropping, retire the pin convention everywhere. |
| Medium | .github/workflows/reusable/safety-checks.yml:52 | Efficiency | .github/CONTRIBUTING.md + DEVELOPMENT_RULES.md require shellcheck | `find … -exec shellcheck {} + \|\| true` — green badge is non-blocking. Make blocking, or ratchet against a baseline file (homelab already has .shellcheck-baseline — single-source candidate). |
| Medium | Makefile:163 + scripts/record-test-pass.sh:6-11 | Efficiency | Clean-tree test discipline | `make test` writes tracked `.test-status` → tree dirty after every test run (corroborated by homelab CONTEXT.md:54). Gitignore it or write under an untracked path. |
| Low | docs/audits/2026-12-03-rule-contradictions.md (was flat in docs/) | Elegance + DRY | doc-structure layering law (dated records in docs/audits, not flat) | Filename typo, flat in docs/, orphaned (no inbound links). Renamed + re-layered in batch A1 (2026-12-11); no inbound links needed updating. |
| Low | docs/audits/DOCUMENTATION_AUDIT_2026-12-01.md:620 | Visual + DRY | Relative-link correctness | `[DEVELOPMENT_RULES.md](DEVELOPMENT_RULES.md)` at wrong depth — needs `../../DEVELOPMENT_RULES.md`. (Confirm docs/audits edit-permitted before fixing; file may be frozen record.) |
| Low | docs/STANDARDS.md:153 | Visual | Link hygiene | `[Link](path/to/doc.md)` placeholder: likely intentional template example — wrap in a code fence or mark as example so link sweeps don't flag it. |
| Low | public_www_content (tracked symlink → ../waltdundore.github.io/) | Elegance | Cross-machine portability | Broken symlink on this machine (target absent). Untrack it or document the sibling-repo requirement at the point of use. |
| Low | docs/developer/DEVELOPMENT_RULES_ANSIBLE_CONTROL.md | DRY | One fact one home | Third stub duplicates the same canonical pointer as DEVELOPMENT_RULES.md stub. Collapse to one pointer (optional). |

## Live facts checked against MCP (sampled 2026-12-11 ~16:00)

- GitHub: 30 branches incl. stale-looking `fix/audit-*`, `clean-1765477195`, `feature/blueprint-l0-probe-20260910`; 0 open issues. Local tree was 63 behind origin/prod at audit start (since fast-forwarded to integrate remote work).
- Uptime-Kuma: `netbox` monitor DOWN while the NetBox API answers; `gx10-6ca0-llm` keyword monitor DOWN while that host serves; malformed `Google` ping target (`https://`). Any doc asserting monitor health is suspect until monitors are fixed/deduped (monitor IaC lives in dundore-homelab).
- Zammad helpdesk states: new / open / pending reminder / pending close / closed; priorities 1 low / 2 normal / 3 high.
- Review scope note: whether the 63 upstream commits already fix the stale pins was not checked pre-merge; re-run the shasum check after any merge before executing A1.

## Execution queue for this repo (awaiting operator go-ahead; nothing executed yet)

- [x] **A1 mechanical** (branch `fix/audit-a1-2026-12-11`, executed 2026-12-11): sha pins dropped (pointer-only law); ANSIBLE_CONTROL stub collapsed (no link inbounds); `.test-status` untracked (was already gitignored); R1 re-layered the 2026-12-03 rule-contradictions record into `docs/audits/` + DOCUMENTATION_MAP row; orphan link-ins added (PROMOTIONS ← BRANCHING_STRATEGY; CIA-Triad row ← README); ahab.conf citations — the 6 DOCUMENTATION_MAP orders were already fixed by the 2026-12-01 rewrite, remaining stale Makefile comment fixed. Skipped: `:620` link inside frozen audit record (also a verbatim AGENTS.md quote). Verify: `make test-refs` + link grep.
- [ ] **A2 layer folding** (from A1 tip): DEVELOPMENT_RULES / BRANCHING_STRATEGY / STANDARDS / UI-UX `<details>` folds; merge any unique homelab ui-ux directives into docs/UI-UX.md (precondition for retiring homelab's fork of the canon).
- [ ] Decide shellcheck: make the workflow step blocking or adopt a single-source baseline.

## Honesty notes

Verified: shasum -a 256 recomputed on both canonical rule files (pins confirmed stale).
Not re-verified post-merge: pin state after the 63 integrated commits. Audit made zero repo
changes; the only write in this repo since is this AUDIT.md.
