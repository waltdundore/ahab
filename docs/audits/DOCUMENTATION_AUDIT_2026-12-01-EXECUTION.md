# Execution record — estate doc audit 2026-12-01 (all 4 phases, operator-approved)

Working record of applying `DOCUMENTATION_AUDIT_2026-12-01.md`. Session: Claude Code on the
operator's Mac (`/Users/waltdundore/git/`), 2026-12-01. All changes uncommitted, for operator
review (`git status` in each repo). Resume from "REMAINING" if interrupted.

## Host divergence (IMPORTANT)

The audit ran on `d701` (`/home/wdundore/git`); this execution ran on the Mac. d701 carries
**unpushed work** the Mac never saw: homelab RUNBOOK-AUTHENTIK-ADMIN.md, RUNBOOK-ZAMMAD.md,
`docs/2026-11-23-gate-toolchain-pin-raise.md`, a 639-line todo.md (local was 499), a newer
doc-structure law (local lacks its §5/§6), and the D10 stray ahab copy under
`.ansible/roles/chrony/chrony/` (Mac: absent — **delete it on d701**). Operator: push/reconcile
d701 before merging this work.

## DONE (this session)

### Phase 2 — deletes
- ahab: 11 empty .md files + `docs/archive/2026-09/docs/architecture/ABOUT_ANSIBLE_CONTROL.md`
  (byte-dup) + `roles/php/README.md` (empty), `docs/cybersecurity/` removed.
- homelab: `.opencode/plans/pending/*_4934/` (contradictory duplicate of done/_2be9).

### Phase 3 — archives
- ahab → `docs/archive/2025-12/` (29 files + new INDEX.md): all `*_2025-12-08*`, SESSION_SUMMARY_*,
  RELEASE_NOTES_v0.1.1, 7 × 2025-12 audits (incl. CLAIMS_VERIFICATION, PLAYBOOK_AUDIT,
  STRUCTURE_AUDIT), SHELL_LIBRARY_* + SHELL_COMMON_QUICK_REFERENCE, PARNAS_PRINCIPLE_GUIDE,
  SAFETY_AUDIT, NETWORK_SWITCH_CREDENTIALS, PRE_RELEASE_CHECK, LESSONS_LEARNED, TECHNICAL_DEBT,
  `.github/workflows/reusable/README.md`, kiro COMPLETION_SUMMARY.
- ahab: module prose (MODULE_ARCHITECTURE, developer/MODULE_SYSTEM, developer/MODULE_FRAMEWORK)
  → `docs/archive/module-system/`; FROZEN.md → `docs/archive/2026-09/`.
- homelab: ledgers/probes/salvage → `docs/archive/2026-08/`; 2 flat dated notes → `docs/archive/`;
  `.opencode/plans/{done,pending-stale}` → `docs/archive/opencode-plans/`; `tests/evidence/` (36)
  → `docs/evidence/` (doctrine home); rot-scan HISTORICAL patterns updated to the new paths.
- D9 renames: `ahab-static-analysis-triage-2026-09-29.md` / `dundore-homelab-static-…`.

### Phase 1+4 — fixes/rewrites
- ahab README.md: rewritten as ~80-line Layer-0 router; canonical name **Automated Host
  Administration & Build** on line 1 (operator-confirmed); explicit agent pointer → AGENTS.md;
  deep sections relocated (Verify → TESTING.md, fresh-box gotchas → PREREQUISITES pointer,
  Layout → DOCUMENTATION_MAP §Repo layout).
- BLUEPRINT.md: human-facing intro paragraph + cross-repo path legend (frozen register rows
  untouched by design).
- DEVELOPMENT_RULES.md: all 13 `ahab.conf` orders replaced (config home = inventory/group_vars/ +
  role defaults); PRIORITIES.md/QUEUE.md rows → helpdesk queue row. New sha256
  `1b05eaf21cc7…db056` re-pinned in both docs/developer/ stubs.
- docs/developer/BRANCHING_STRATEGY.md → hash-pinned pointer stub (D1; root canonical).
- AGENTS.md (ahab): pointer-stub sentence corrected, `../` on spark-delegation path, stale
  "sweep is coming (queue 15)" reworded, NEW "Work intake and human handoff" section (helpdesk).
- DOCUMENTATION_MAP.md: rewritten as pure fact→owner index + repo layout + map rules (ahab.conf
  contradiction gone).
- TESTING.md: rewritten; ahab.conf refs corrected; absorbed README's Verify-a-change + milestone
  red reading; branch names fixed to prod/dev.
- ABOUT.md: rewritten ~110 lines (mission/story kept, false docker-compose commitment corrected,
  stale release/architecture duplication replaced by owner table).
- START_HERE.md: 3 absolute GitHub URLs → `../dundore-homelab/…` relative.
- Logo sweep: 16 refs fixed across 15 live files (correct relative depth; archive left frozen).
- Dead links fixed: NETWORK_SWITCHES (GUI doc), PREREQUISITES (3), SECURITY_MODEL (3),
  SECURITY_CIA_TRIAD (3 cross-repo/removed-path notes), inventory/README (2), inventory/prod (1).
- audit/README.md:78 + scripts/lib/README.md load_config note + PARNAS_QUICK_REFERENCE banner
  (ahab.conf never existed).
- docs/standards/doc-structure.md: NEW — promoted tier-1 doc law (D13), provenance noted;
  homelab original remains site law of record.
- .compliance/README, BRANCHING_STRATEGY (incident → BLUEPRINT), STANDARDS example URL → archive.
- dnscontrol: README rewritten (containerized route, make help/check/preview, no-push-target law,
  TYPE key, estate tier placement, stale record tables dropped); NEW creds.json.example,
  docs/workflow.md, docs/records.md.
- homelab todo.md: trimmed 499 → exactly 400 lines via lawful I-03 relocation (NEW files:
  docs/standards/secrets-laws-2026-08-21.md (§7.2/7.3 verbatim),
  docs/plans/selinux-codification-2026-08-20.md, docs/plans/hub-vantage-probe-2026-08-23.md,
  docs/plans/i03-restructure-steps-2026-08-23.md, docs/audits/banking-deploy-2026-09.md);
  header now routes new work to helpdesk; "Now" block regenerated 2026-12-01; moved-path pointers
  updated. bin/law-gate.sh now enforces todo.md ≤400 lines / <2000-char lines.
- homelab AGENTS.md: history-dir paths updated (archive/evidence); NEW outbound rule — human-only
  work leaves as a helpdesk ticket with detailed instructions (helpdesk.dundore.net).
- ~/.pi (auditor-host pi config, reviewed per operator request): SYSTEM.md opening contradiction
  fixed ("over audit"), NEW "Work intake and human handoff (estate doctrine)" under Deployment
  (intake = helpdesk/estate queue; handoff = ticket with what/why/commands/verify; PM still
  dispatches the I/O). `~/.pm` does not exist on this Mac — likely on a gx10 host; not reviewed.

## Audit verdicts REJECTED (with evidence)

1. **PROMOTIONS merge (D6)** — WRONG: both files are per-repo append-only ledgers written by
   `scripts/promote-to-prod.sh:289` (ahab) and `bin/promote-to-prod.sh:365` (homelab). Merging
   would break the script and delete ledger lines. Both kept.
2. **generate-docker-compose.py "exits 0 on error"** — did not reproduce: exits 1 on every error
   path on this tree (the audit's measurement likely captured a pipe's exit status).
3. **ARCHIVE verdicts on live-directory READMEs** (inventory/, inventory/prod/, scripts/ci|lib|
   needs-refactoring|validators/, tests/validators/) — kept per audit §5.1's own "leaf READMEs
   stay"; mechanical defects fixed instead.
4. **ARCHIVE verdicts on ahab/evidence/*.md** — kept per audit §6 do-not-touch (append-only probe
   records).

## REMAINING — ALL CLOSED 2026-12-01 (same session, after the interrupt)

1. ✅ REFERENCE.md: the local 643-line copy proved far healthier than d701's 866-line version —
   §1-§8 and §10-§13 carry dated 2026-10/11 corrections and stay. The one real defect was §9
   duplicating the secrets laws: its L1-L8 table now points at
   `docs/standards/secrets-laws-2026-08-21.md`, keeping only the measured local state. d701's
   copy still needs its own prune when reconciled.
2. ✅ homarr plan split: `homarr-front-door-2026-11-14.md` now 219 lines (decision/design/plan);
   §11-§18 evidence moved verbatim to `homarr-front-door-2026-11-14-evidence.md` (544 lines).
3. ✅ awx_pipeline README: 2 of the 3 flagged paths were audit false positives (role-relative);
   the collection-internal `controller_api.py` path qualified.
4. ✅ `docs/audits/00-INDEX.md` created (chains + single records + cross-repo pointers).
5. ✅ Verification sweep: **0 dead links in live docs across all three repos**; live
   `tests/evidence/` citations repointed to `docs/evidence/` (BOOTSTRAP, OPEN-QUESTIONS, ahab
   SPEC.md, module-0-bootstrap GitHub URL); functional code repointed: `bin/rot-scan.sh`
   exclusion glob, `scripts/name_audit.sh` (it WRITES evidence — now to docs/evidence/),
   `scripts/secret-scan.sh` exclusion; `bash -n` green on all three; `bin/law-gate.sh` run:
   **0 fail, 1 warn** (pre-existing N-03), new check reports `todo.md 400/400 lines`.
6. Open design question for the operator (~/.pi): SYSTEM.md's general sections tell the lead to
   edit directly, while the Deployment section forbids PM workspace I/O — state WHEN the
   3-machine doctrine applies (e.g. "when running on gx10-6ca0"), or move it into a mode card.
   Also `~/.pm` was not found on the Mac — review it on the host that carries it.

Frozen-record citations of old paths (Makefile comments, roles/* comments, dated audits citing
`tests/evidence/`) were deliberately left: they cite history by its historical name.

## Commit guidance (operator)

Suggested per-repo commits: (1) deletes+archives, (2) rewrites+fixes, (3) new files. All moves
used `git mv`; nothing pushed. dnscontrol is on `dev`; ahab/homelab on `prod` — branch per your
branching law before committing if required.
