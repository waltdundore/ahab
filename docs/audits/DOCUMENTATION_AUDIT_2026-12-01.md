<!-- STATUS: active · OWNER: PM (ahab program) · LAST AUDIT: 2026-12-01 · EXPIRES: 2027-03-01
Report only. No documentation file was edited, moved, or deleted to produce this audit. -->

# Documentation Audit — AHAB estate · 2026-12-01

Full audit of every Markdown file in the three-repo AHAB estate against four criteria:
**A** correctness, **B** reader experience / customer-service quality, **C** currency and
non-duplication, **D** progressive disclosure and context economy. **No file was modified.**
Every claim below is backed by a command that was actually run; the checks and their exact
scope are in §0 and the limits of the method are in §7.

---

## 0. Scope, inventory, and method

### 0.1 Path reality first

The brief named `/Users/waltdundore/git/…`. **`/Users` does not exist on this host.** `hostname`
returns `d701.dundore.net`; the three repositories live under `/home/wdundore/git/`. All findings
are against those roots:

| Repo | Root used | Role |
|---|---|---|
| ahab | `/home/wdundore/git/ahab` | tier-1 control repo (program authority, module-system intent, gates, templates) |
| dundore-homelab | `/home/wdundore/git/dundore-homelab` | tier-2 site repo (dundore.net / whitecountyschools.net inventory + roles + machinery) |
| dundore-dnscontrol | `/home/wdundore/git/dundore-dnscontrol` | DNS-as-code (DNSControl + Namecheap) |

### 0.2 Inventory — 301 files audited, 0 skipped

| Repo | `.md` files | lines | bytes |
|---|---|---|---|
| ahab | 157 | 45,936 | 1,471,233 |
| dundore-homelab | 143 | 15,040 | 1,442,102 |
| dundore-dnscontrol | 1 | 255 | 5,980 |
| **Total audited** | **301** | **61,231** | **2,919,315** |

**This figure equals the git-tracked `.md` count exactly** (`git ls-files '*.md'` → 157 / 143 / 1),
so nothing tracked was missed and nothing untracked was smuggled in.

Two exclusions beyond the brief's `.git/` and `node_modules/`, both stated because they change the
numbers: `dundore-homelab/.ansible/` (173 `.md`) and `dundore-homelab/.venv/` (65 `.md`) are
**gitignored vendored dependency trees** — `.gitignore:37` and `.gitignore:47` — holding ansible
collections and pip `site-packages`. They are the same category as `node_modules/` and are not AHAB
documentation. Auditing them would have added 238 upstream files and zero signal.

The brief estimated ahab at "~290 md files". The real first-party count for ahab is **157**; ~290 is
close to the **estate-wide** total of 301. The count in the brief appears to have merged the repos.

Composition of the 301:

| Band | Files | Note |
|---|---|---|
| Inside `docs/archive/` | 56 | 55 in ahab, 1 in homelab |
| `tests/evidence/` (homelab) | 37 | 724 KB of dated evidence passes |
| `.opencode/` (homelab) | 23 | 14 plan artifacts, 9 agent skills |
| `tests/fixtures/` (homelab) | 7 | intentional test inputs, not prose |
| Everything else (live, hand-written) | 178 | |

### 0.3 Method

Four mechanical sweeps over **100% of the 301 files**, then targeted content reads of every file the
sweeps implicated, then a cross-repo pass:

1. **Markdown link integrity** — 410 relative links extracted and resolved against the containing
   directory, the repo root, and the estate root. Result: **163 dead**.
2. **Backticked path integrity** — every `` `a/b/c.ext` `` token resolved across all three repos,
   then filtered for placeholders, absolute paths, and examples. Result: **418 unresolvable**,
   **257 of them in live (non-archive, non-evidence) docs**. This sweep matters because most AHAB
   docs cite files in backticks, not links — a link-only check would have missed the largest class.
3. **Duplicate detection** — md5 over every file plus same-basename clustering.
4. **Size / depth / vintage** — lines, bytes, and last-commit date per file.

Verdicts were assigned by explicit rule (dead or empty content, exact-duplicate hash, dated-record
placement, budget breach, self-contradiction) with per-file overrides only where a specific command
established the finding. Files with no mechanical defect and no implicated claim are `KEEP`.

**What this method cannot do** is judge the prose quality of 178 live documents by close reading.
§3 grades B and D on evidence it can name — purpose-in-first-lines, self-declared staleness,
size against an approved budget, register narration inside a user-facing page — and §7 lists what
was left unverified. Do not read a `pass` in column B as a design endorsement.

---

## 1. Executive summary

### 1.1 Overall health

**The estate is bimodal, and the gap is governance, not writing quality.** `dundore-homelab`'s
entry-point set is the best documentation engineering found anywhere in the three repos: its README
routes by four reader moments, **20 of 20 cited paths resolve and all 15 documented `make` targets
exist**, its layering law (`docs/standards/doc-structure-2026-08-23.md` §5) is partly compiled into
executable gates (`bin/law-gate.sh`, `bin/rot-scan.sh`), it publishes a "Known not green — do not
chase it, do not cite it as evidence" section, and its own prior doc audit
(`docs/audits/2026-11-23-human-docs-audit.md`) filed two P0 defects that are **verifiably fixed in
the tree today**. `ahab`'s `README.md` and `START_HERE.md` are equally rigorous about their own
claims — every line-numbered assertion in `ahab/README.md` checked out exactly, including the
safety-critical warning that bare `make` silently resolves to `checkpoint` (`git add -A` + `commit`
+ `tag`), which this audit re-confirmed by dry-run. The rot sits in the long tail: **ahab never
adopted homelab's doc-structure law**, so the repo that *is* the tier-1 authority carries 68 files
untouched since December 2025, 11 empty files, a self-contradicting documentation map, and a
canonical rules file whose central instruction refers to a config file that has never existed. Of
301 files, 138 are sound as-is, 39 need minor edits, 6 need
rebuilding, 2 need merging,
and 116 have expired or document nothing.

### 1.2 Top 10 highest-impact problems

| # | Problem | Evidence | Impact |
|---|---|---|---|
| 1 | **`ahab.conf` is a phantom authority.** The file AGENTS.md declares canonical orders contributors to use a config file that does not exist and never existed. | `ahab/DEVELOPMENT_RULES.md:103,310-313,318,320,376,379,380,415,455` (13 orders); `TESTING.md:76,92,93`; `DOCUMENTATION_MAP.md:100,183,186,187,190,200,273`; `audit/README.md:78`; 154 mentions across live docs. `find` for `ahab.conf` → only an audit *document*; `git log --all -- ahab.conf` → **empty, never tracked**. | A contributor following the binding rules builds against nothing. Worse, `Vagrantfile:11` `return config unless File.exist?(config_file)` means the code **silently falls back to the hardcoded defaults the rules forbid** — the DRY law is inverted, quietly. |
| 2 | **68 live files are 2025-12 fossils.** | 77 of 301 files were last committed in Dec 2025; only 9 are in `docs/archive/`. `ahab/docs/` flat alone holds 12 `*_2025-12-08.*` files plus 3 `SESSION_SUMMARY_*`, all last touched `2025-12-11` — ~12 months stale. | A quarter of the estate asserts a state of the system a full year and one total restructure out of date. |
| 3 | **`docs/DOCUMENTATION_MAP.md` contradicts itself and routes to the retired set.** | Its own row 30 says `REMOVED 2026-09-28: ahab.conf does not exist`, while lines 100/183/186/187/190/200/273 still *order* the reader to `Always read from ahab.conf`, `Update ahab.conf (single source of truth)`, and ship a `source ahab.conf` snippet. Three rows name **archived** files as authoritative (Work Queue → `docs/archive/2026-09/QUEUE.md`, Improvements, Executive Summary). Omission counts: `BLUEPRINT` 1, `SPEC.md` 0, `AGENTS` 0, `GLOSSARY` 0, `UI-UX` 0. | The file whose stated purpose is "Know which file is authoritative for what" is the least trustworthy file in the repo, and it is linked from the README. |
| 4 | **~3,000 lines of live module docs describe a subsystem with no implementation, and its flagship command fails.** | `ls modules/` → **0 entries**; `find -name module.yml` → nothing. Running the documented path: `python3 scripts/generate-docker-compose.py apache` → `✗ Error: Module apache not found at /home/wdundore/git/ahab/modules/apache/module.yml` — **while exiting 0**. `docs/MODULE_ARCHITECTURE.md:196,222` still says `mkdir ahab/modules/apache` / `vim ahab/modules/apache/module.yml`. | Three live docs (`MODULE_ARCHITECTURE.md` 333L, `developer/MODULE_SYSTEM.md` 464L, `developer/MODULE_FRAMEWORK.md` 431L) teach steps that cannot be executed. The exit-0-on-error also breaks ahab's own D-39 law that failure must be loud. |
| 5 | **A full copy of ahab (157 `.md`) sits untracked inside homelab's vendored role tree.** | `dundore-homelab/.ansible/roles/chrony/chrony/` contains `docs/`, `audit/`, `playbooks/`, `scripts/`, `tests/`, `.kiro/`… `diff -rq ahab/docs <stray>/docs` → **6 files already differ** (e.g. `FROZEN.md`: ahab `620e737a7c` vs stray `c525114926`). | Any agent globbing `**/*.md` in homelab gets 157 near-current counterfeits of the control repo's docs. Gitignored, so no gate sees it and no `git status` warns. |
| 6 | **`homelab/docs/REFERENCE.md` — named layer-1 authority — is 88 KB of self-declared stale copy.** | Header: *"Most of the body below is verbatim pre-2026-09-11 README copy… Anything not re-confirmed against `roles/`, `playbooks/`, `.github/`, or `Makefile` is history, not status."* It then enumerates DEAD claims preserved inside itself (`pipeline-run` deleted in `1b8f589`, `data/flame` never existed, `secrets/vault.yml` never existed). 866 lines / 88,483 bytes. | `AGENTS.md` lists it as authority #4 and README routes three sections into it. A reader or agent pays 88 KB to reach one answer, much of it text the file itself says is not status. |
| 7 | **`homelab/todo.md` breaches its own operator-approved budgets and no gate notices.** | `doc-structure-2026-08-23.md` §4 acceptance: `todo.md ≤ 400 lines`, `every line < 2000 chars`. Actual: **639 lines** (60% over) and **one line of 4,802 chars**. `bin/law-gate.sh:93` runs the length check against `CONTEXT.md` only. | The budget law is real, the enforcement is real, and the file the law names is the one the script never reads. |
| 8 | **`dundore-dnscontrol/README.md` — the only doc in repo 3 — has a setup path that fails on this host.** | `cp creds.json.example creds.json` → **`creds.json.example` does not exist** (repo holds `creds.json`, `dnsconfig.js`, `preview.sh`, `push.sh`, `preview`). The README's JSON omits the `"TYPE": "NAMECHEAP"` key the working `creds.json` carries. It says `brew install dnscontrol` (macOS) on a Linux control node and documents raw `dnscontrol preview`/`push`, while the repo's actual wrappers run `docker run … ghcr.io/stackexchange/dnscontrol` — **0 mentions of `preview.sh`/`push.sh`**. **0 mentions of ahab, homelab, tier, module, or fleet.** Last touched 2026-08-18. | A new operator cannot set the DNS repo up from its own documentation, and cannot tell from any doc that it belongs to the modular system. |
| 9 | **61 of 67 logo references are dead** — copy-paste boilerplate that resolves from exactly one depth. | `ahab/ABOUT.md:3` → `![Ahab Logo](ahab/docs/images/ahab-logo.png)`; from the repo root that needs `docs/images/…`. Forms in use: `docs/images/` ×36, `../docs/images/` ×20, `ahab/docs/images/` ×5, `../../docs/images/` ×4, raw-URL ×2. Only 6 of 67 resolve. | Broken imagery on ~40 live pages including `ABOUT.md`, `DOCUMENTATION_MAP.md`, and all of `docs/audits/` — the visible signature of untested docs in a repo whose stated law is that docs are tested like code. |
| 10 | **`AGENTS.md` misdescribes its own rules tree, and the duplicate it misses is real.** | `AGENTS.md`: *"the files under `docs/developer/` are pointer stubs, not rules."* Actual: `developer/BRANCHING_STRATEGY.md` **184 lines**, `developer/MODULE_SYSTEM.md` **464**, `developer/MODULE_FRAMEWORK.md` **431** — full bodies. `diff ahab/BRANCHING_STRATEGY.md ahab/docs/developer/BRANCHING_STRATEGY.md` → **3 lines, consisting only of the logo line**. Two more are 0 bytes. | An agent trusting the contract edits rules in the wrong place, or assumes a 464-line file is a stub. This is the exact duplication the brief asked about, and the contract's answer about it is wrong. |

**Also material:** 418 unresolvable backticked paths (257 in live docs); 11 empty tracked `.md`
files (6 live); the two `2026-09-29-static-analysis-triage.md` files in different repos sharing one
name; `SESSION_SUMMARY_2024-12-08.md` whose H1 reads *"December 8, 2025"*; `ahab/docs/PROMOTIONS.md`
(25L, 2026-09-29) vs homelab's (99L, 2026-11-17) as divergent copies of one subject.

---

## 2. Scorecard — all 301 files

`A` correctness · `B` reader experience · `C` currency/non-duplication · `D` progressive disclosure.
✅ pass · ⚠️ warn · ❌ fail. Sorted worst-first within each repo band.

**Tally:** KEEP 138 · ARCHIVE 102 · FIX 39 · DELETE 14 · REWRITE 6 · MERGE-INTO 2 · **total 301**

### 2.1 ahab — tier-1 control repo (157 files)
| File | A | B | C | D | Verdict | Reason |
|---|---|---|---|---|---|---|
| `ahab/ABOUT.md` | ❌ | ❌ | ❌ | ❌ | **REWRITE** | logo link 'ahab/docs/images/ahab-logo.png' dead from repo root; 'Commitment: every build produces a working docker-compose.yml' false (modules/ empty, generator errors); L17-22 is AI-authorship history, not reader task; 826 lines duplicating README territory |
| `ahab/docs/BRANDING_STANDARDS.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/ERROR_MESSAGE_GUIDELINES.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/archive/2026-09/STANDARDS_DATA_GOVERNANCE.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/archive/2026-09/TASK_15.2_COMPLETION_SUMMARY.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/archive/2026-09/docs/development/DOCKER_MODULE_SYSTEM.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/archive/2026-09/docs/development/TEST_PROMOTION.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/archive/ACCOUNTABILITY.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/cybersecurity/ZERO_TRUST_DEVELOPMENT.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/developer/DOCKER_MODULE_SYSTEM.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/developer/TEST_PROMOTION.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/roles/php/README.md` | ❌ | ❌ | ❌ | ❌ | **DELETE** | 0 bytes / 0 lines — an empty tracked file that documents nothing and is indexed by the doc map |
| `ahab/docs/DOCUMENTATION_MAP.md` | ❌ | ⚠️ | ❌ | ❌ | **REWRITE** | 'Last Updated: December 8, 2025'; still orders the reader to use ahab.conf 6x (L100/183/186/187/190/200/273) in the same file whose own row says 'REMOVED 2026-09-28: ahab.conf does not exist'; declares 3 archived files authoritative; omits BLUEPRINT(1)/SPEC(0)/AGENTS(0)/GLOSSARY(0)/UI-UX(0) |
| `ahab/docs/SESSION_SUMMARY_2024-12-08.md` | ❌ | ❌ | ❌ | ⚠️ | **ARCHIVE** | filename says 2024-12-08, H1 says 'Development Session Summary - December 8, 2025' — mis-dated; overlaps SESSION_SUMMARY_2025-12-08.md covering the same day; 6 unresolvable paths incl. docs/DRY_FIX_WEB_CONTENT.md now archived |
| `ahab/docs/MODULE_ARCHITECTURE.md` | ❌ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | documents the module system as usable while modules/ holds 0 entries and `make install MODULES=apache` fails at 'Module apache not found at .../modules/apache/module.yml'; step-by-step instructions (mkdir/vim ahab/modules/apache/module.yml) cannot be followed |
| `ahab/docs/developer/MODULE_FRAMEWORK.md` | ❌ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | documents the module system as usable while modules/ holds 0 entries and `make install MODULES=apache` fails at 'Module apache not found at .../modules/apache/module.yml'; step-by-step instructions (mkdir/vim ahab/modules/apache/module.yml) cannot be followed |
| `ahab/docs/developer/MODULE_SYSTEM.md` | ❌ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | documents the module system as usable while modules/ holds 0 entries and `make install MODULES=apache` fails at 'Module apache not found at .../modules/apache/module.yml'; step-by-step instructions (mkdir/vim ahab/modules/apache/module.yml) cannot be followed |
| `ahab/docs/development/SHELL_LIBRARY_CONSOLIDATION.md` | ❌ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 migration plan; cites scripts/lib/colors.sh and scripts/lib/shell-common.sh, neither of which exists (scripts/lib has 18 other files) |
| `ahab/docs/development/SHELL_LIBRARY_MIGRATION_CHECKLIST.md` | ❌ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 2025-12 migration checklist, 8 unresolvable backticked paths, same dead lib files |
| `ahab/DEVELOPMENT_RULES.md` | ❌ | ⚠️ | ⚠️ | ⚠️ | **REWRITE** | declared canonical by AGENTS.md yet 13 instructions cite ahab.conf, a file never tracked in git history and absent from disk; Vagrantfile:11 silently falls back to the hardcoded defaults the rules forbid; L455 lists PRIORITIES.md, removed 2026-09-28 |
| `ahab/audit/README.md` | ❌ | ⚠️ | ⚠️ | ⚠️ | **FIX** | L78 'Verifies Single Source of Truth (ahab.conf usage)' — the gate validates a file that has never existed; logo link dead |
| `ahab/docs/COMPLIANCE_AUDIT_FIX_2025-12-08.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/DOCUMENTATION_DRY_FIX_2025-12-08.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/DRY_FIX_SUMMARY_2025-12-08.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/MODULE_CLEANUP_2025-12-08.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/PLAYBOOK_REORGANIZATION_2025-12-08.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/QUEUE_PROCESSING_2025-12-08.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/RELEASE_NOTES_v0.1.1.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/REPOSITORY_CLEANUP_2025-12-08.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/SESSION_SUMMARY_2025-12-08.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/docs/SESSION_SUMMARY_2025-12-08_PLAYBOOKS.md` | ⚠️ | ❌ | ❌ | ⚠️ | **ARCHIVE** | one-time 2025-12 session/fix record, last touched 2025-12-11 (~12 months stale), narrates what was done rather than serving a task, dead logo link |
| `ahab/.kiro/specs/containerize-python-tools/COMPLETION_SUMMARY.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-time record living in a user-facing path |
| `ahab/docs/PROMOTIONS.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **MERGE-INTO dundore-homelab/docs/PROMOTIONS.md** | same basename, different content: ahab copy 25 lines/2026-09-29 vs homelab copy 99 lines/2026-11-17; the homelab copy is current and routed from its README, the ahab copy is an unmaintained remnant |
| `ahab/docs/archive/2026-09/docs/architecture/ABOUT_ANSIBLE_CONTROL.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **DELETE** | byte-identical duplicate (md5 48748ee43cea) of ABOUT.md in the same directory |
| `ahab/docs/audits/AHAB_CONF_AUDIT_2025-12-08.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 2025-12 audit of a doc set retired in the 2026-09-11 restructure; CLAIMS_VERIFICATION is 'Last Updated: December 7, 2025'; all carry dead logo links; superseded by dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md |
| `ahab/docs/audits/CLAIMS_VERIFICATION.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 2025-12 audit of a doc set retired in the 2026-09-11 restructure; CLAIMS_VERIFICATION is 'Last Updated: December 7, 2025'; all carry dead logo links; superseded by dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md |
| `ahab/docs/audits/DOCUMENTATION_AUDIT_2025-12-08.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 2025-12 audit of a doc set retired in the 2026-09-11 restructure; CLAIMS_VERIFICATION is 'Last Updated: December 7, 2025'; all carry dead logo links; superseded by dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md |
| `ahab/docs/audits/DOCUMENTATION_DRY_AUDIT_2025-12-08.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 2025-12 audit of a doc set retired in the 2026-09-11 restructure; CLAIMS_VERIFICATION is 'Last Updated: December 7, 2025'; all carry dead logo links; superseded by dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md |
| `ahab/docs/audits/DRY_AUDIT_2025-12-08.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 2025-12 audit of a doc set retired in the 2026-09-11 restructure; CLAIMS_VERIFICATION is 'Last Updated: December 7, 2025'; all carry dead logo links; superseded by dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md |
| `ahab/docs/audits/PLAYBOOK_AUDIT.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 2025-12 audit of a doc set retired in the 2026-09-11 restructure; CLAIMS_VERIFICATION is 'Last Updated: December 7, 2025'; all carry dead logo links; superseded by dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md |
| `ahab/docs/audits/STRUCTURE_AUDIT.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 2025-12 audit of a doc set retired in the 2026-09-11 restructure; CLAIMS_VERIFICATION is 'Last Updated: December 7, 2025'; all carry dead logo links; superseded by dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md |
| `ahab/docs/developer/BRANCHING_STRATEGY.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **MERGE-INTO ahab/BRANCHING_STRATEGY.md** | diff against the root copy is 3 lines and consists only of the logo line — a substantive byte-identical duplicate, not the pointer stub AGENTS.md claims |
| `ahab/evidence/2026-09-11-estate-hygiene.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-time record living in a user-facing path |
| `ahab/evidence/2026-09-19-module-core-verification.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-time record living in a user-facing path |
| `ahab/evidence/d79-transport-sweep-2026-09-14.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-time record living in a user-facing path |
| `ahab/.compliance/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/.github/CONTRIBUTING.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/.github/PULL_REQUEST_TEMPLATE.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/.github/SECURITY.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/.github/workflows/reusable/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 3 unresolvable path reference(s) |
| `ahab/.kiro/specs/containerize-python-tools/design.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/.kiro/specs/containerize-python-tools/requirements.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/.kiro/specs/containerize-python-tools/tasks.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/AUDIT_PLAN.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | 4 backticked paths resolve to nothing in any of the three repos |
| `ahab/BLUEPRINT.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | single source of truth by law and behaves like it; but 11 backticked paths do not resolve from the audited three repos (aitora/, geekend, ahab-secrets/, playbooks/site.yml, template/CONTEXT.md) with no repo qualifier, so a cold reader cannot open them |
| `ahab/BRANCHING_STRATEGY.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/LESSONS_LEARNED.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 7 unresolvable path reference(s) |
| `ahab/TECHNICAL_DEBT.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 4 unresolvable path reference(s) |
| `ahab/config/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/docs/ANSIBLE_STIG_COMPLIANCE.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/docs/DOCKER_STIG_COMPLIANCE.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/docs/FROZEN.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | explicitly frozen ex-README, honest about it, but renders a live 'license CC BY-NC 4.0' badge (superseded by Apache-2.0 2026-10-09) and carries 7 dead links; README already labels it 'claims unre-verified' |
| `ahab/docs/NETWORK_SWITCH_CREDENTIALS.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 1 unresolvable path reference(s) |
| `ahab/docs/PRODUCTION_DEPLOYMENT.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/docs/PRODUCTION_SETUP.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/docs/RELEASE_CHECKLIST.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/docs/SECRETS_ARCHITECTURE.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/docs/SECURITY_CIA_TRIAD.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | 4 backticked paths resolve to nothing in any of the three repos |
| `ahab/docs/SECURITY_MODEL.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 1 unresolvable path reference(s) |
| `ahab/docs/architecture/SAFETY_AUDIT.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 1 unresolvable path reference(s) |
| `ahab/docs/development/PARNAS_PRINCIPLE_GUIDE.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 3 unresolvable path reference(s) |
| `ahab/docs/development/PARNAS_QUICK_REFERENCE.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/docs/development/SHELL_COMMON_QUICK_REFERENCE.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | 2025-12 shell-lib reference, dead logo link, superseded by scripts/lib/README.md |
| `ahab/inventory/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 1 unresolvable path reference(s) |
| `ahab/inventory/dev/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/inventory/prod/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 1 unresolvable path reference(s) |
| `ahab/inventory/workstation/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/roles/apache/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/scripts/PRE_RELEASE_CHECK.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 5 unresolvable path reference(s) |
| `ahab/scripts/ci/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 3 unresolvable path reference(s) |
| `ahab/scripts/lib/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 2 unresolvable path reference(s) |
| `ahab/scripts/needs-refactoring/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 1 unresolvable path reference(s) |
| `ahab/scripts/validators/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 5 unresolvable path reference(s) |
| `ahab/tests/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/tests/unit/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | last touched 2025-12-11 (2025-12 fossil era), 0 unresolvable path reference(s) |
| `ahab/tests/validators/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | last touched 2025-12-11 (2025-12 fossil era), 6 unresolvable path reference(s) |
| `ahab/START_HERE.md` | ⚠️ | ✅ | ✅ | ⚠️ | **FIX** | best reader-facing doc in the estate; but 3 of its outbound routes are absolute GitHub URLs to the sibling repo (BOOTSTRAP/ONBOARDING/OPEN-QUESTIONS) while README uses ../ relative paths, so offline/cold clones dead-end |
| `ahab/README.md` | ✅ | ⚠️ | ✅ | ⚠️ | **FIX** | every line-numbered claim verified true (Makefile:11, .safety:26-28/33-42, apache:60, rpi:12, deploy-workstation:15); but 142 lines / 14.2 KB is an encyclopedia, not a Layer-0 router, and D-45/D-18/D-29 register prose is inlined |
| `ahab/TESTING.md` | ❌ | ⚠️ | ⚠️ | ✅ | **FIX** | L76/92/93 instruct 'source ahab.conf' and 'ahab.conf - all configuration'; ahab.conf does not exist and is not in git history |
| `ahab/docs/NETWORK_SWITCHES.md` | ⚠️ | ⚠️ | ⚠️ | ✅ | **FIX** | 1 dead internal link(s) |
| `ahab/docs/PREREQUISITES.md` | ⚠️ | ⚠️ | ⚠️ | ✅ | **FIX** | 2 dead internal link(s) |
| `ahab/docs/STANDARDS.md` | ⚠️ | ⚠️ | ⚠️ | ✅ | **FIX** | 1 dead internal link(s) |
| `ahab/AGENTS.md` | ⚠️ | ⚠️ | ✅ | ✅ | **FIX** | claim 'the files under docs/developer/ are pointer stubs, not rules' is false: BRANCHING_STRATEGY.md 184L, MODULE_SYSTEM.md 464L, MODULE_FRAMEWORK.md 431L are full bodies; 'A sweep is coming now (queue 15)' is stale prospective voice; spark-delegation path needs ../ |
| `ahab/docs/archive/2026-09/.clean-publish-backup/SECRETS_REPOSITORY.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 3 dead link(s), expected for a moved tree |
| `ahab/docs/archive/2026-09/EXECUTIVE_SUMMARY.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 2 dead link(s), expected for a moved tree |
| `ahab/docs/archive/2026-09/QUEUE.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 1 dead link(s), expected for a moved tree |
| `ahab/docs/archive/2026-09/README-ROOT.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 8 dead link(s), expected for a moved tree |
| `ahab/docs/archive/2026-09/docs/DRY_REFACTORING_INDEX.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 4 dead link(s), expected for a moved tree |
| `ahab/docs/archive/2026-09/docs/ERROR_MESSAGE_IMPROVEMENTS.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 3 dead link(s), expected for a moved tree |
| `ahab/docs/archive/2026-09/docs/LOW_HANGING_FRUIT.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 3 dead link(s), expected for a moved tree |
| `ahab/docs/archive/2026-09/docs/architecture/ABOUT.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 1 dead link(s), expected for a moved tree |
| `ahab/docs/archive/2026-09/docs/architecture/SPECIFICATIONS.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 1 dead link(s), expected for a moved tree |
| `ahab/docs/archive/README-ROOT.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement; 11 dead link(s), expected for a moved tree |
| `ahab/docs/audits/2026-09-29-static-analysis-triage.md` | ✅ | ✅ | ⚠️ | ✅ | **FIX** | valid triage record but shares its exact filename and date with the homelab file of the same day — rename to disambiguate |
| `ahab/CHANGELOG.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/SPEC.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | layer-1 design doc, current (2026-10-09), license decision B-011 recorded consistently |
| `ahab/docs/FUTURE_FEATURES.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/docs/GLOSSARY.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/docs/PEDAGOGY.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/docs/PLATFORM.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/docs/SHARED_LIBRARIES_GUIDE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/docs/UI-UX.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/docs/archive/2026-09/DRY_VIOLATIONS_FIXED.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/GEORGIA_STANDARDS_VERIFICATION.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/GITHUB_PAGES_STATUS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/IMPROVEMENTS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/MILESTONE_SYSTEM_IMPLEMENTATION_SUMMARY.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/MODULAR_ARCHITECTURE_ENHANCEMENT.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/PREREQUISITES_IMPLEMENTATION_SUMMARY.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/PUSH_INSTRUCTIONS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/PUSH_STATUS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/REPOSITORY_RENAME.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/TASK_STANDARDS_MAPPING_SUMMARY.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/WORKSTATION_TESTING_IMPLEMENTATION.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/config/CREDENTIAL_INTERFACE_DESIGN.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/config/M0.5.2_COMPLETION_SUMMARY.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/COLOR_CONSOLIDATION.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/DRY_COLOR_CONSOLIDATION.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/DRY_FIX_WEB_CONTENT.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/DRY_REFACTORING_COMPLETE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/DRY_VIOLATIONS_AUDIT.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/GIT_PUSH_ERROR_HANDLING.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/MAKEFILE_CONFIG_DRY_FIX.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/REFACTORING_SUMMARY.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/SCRIPT_DRY_ANALYSIS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/VAGRANTFILE_REFACTORING.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/WORKFLOW_IMPROVEMENT.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/architecture/GEORGIA_STANDARDS_VERIFICATION.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/architecture/MODULE_ARCHITECTURE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/development/MODULE_FRAMEWORK.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/docs/development/MODULE_SYSTEM.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/scripts/TASK_1_COMPLETION.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/2026-09/zero-trust-example-report.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/COMPLIANCE_AUDIT_FIX_2025-12-08.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/module-system/DOCKER_MODULE_GUIDE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/module-system/MODULE_MIGRATION_CHECKLIST.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/module-system/MODULE_MIGRATION_GUIDE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/module-system/MODULE_REPOSITORY_STRUCTURE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/module-system/MODULE_SYSTEM_SUMMARY.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/archive/module-system/MODULE_VERSIONING_GUIDE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `ahab/docs/developer/DEVELOPMENT_RULES.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | correct pointer stub; embedded sha256 b76115e5…bdc789 verified to match the canonical file exactly |
| `ahab/docs/developer/DEVELOPMENT_RULES_ANSIBLE_CONTROL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | correct pointer stub to canonical rules |
| `ahab/docs/learn/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/docs/learn/module-0-bootstrap.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/docs/state/PROBED-2026-09.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `ahab/playbooks/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
### 2.2 dundore-homelab — tier-2 site repo (143 files)
| File | A | B | C | D | Verdict | Reason |
|---|---|---|---|---|---|---|
| `dundore-homelab/docs/REFERENCE.md` | ⚠️ | ⚠️ | ❌ | ❌ | **REWRITE** | 866 lines / 88 KB and self-declares 'Most of the body below is verbatim pre-2026-09-11 README copy … Anything not re-confirmed … is history, not status', with a list of DEAD claims preserved inside it — the file AGENTS.md names as layer-1 authority would spend an agent's context on superseded text |
| `dundore-homelab/todo.md` | ⚠️ | ⚠️ | ❌ | ❌ | **REWRITE** | 639 lines against its own operator-approved budget of ≤400 (doc-structure §4), and one line of 4802 chars violates the hard <2000-char rule — law-gate.sh:93 checks only CONTEXT.md, so neither breach fails a gate |
| `dundore-homelab/docs/plans/homarr-front-door-2026-11-14.md` | ✅ | ⚠️ | ⚠️ | ❌ | **FIX** | current plan (2026-11-26) correctly placed under docs/plans/, but 842 lines / 70 KB in one file — an agent opening it pays 70 KB for the decision it needs |
| `dundore-homelab/.opencode/plans/done/docs_validate-banking-app-against-dundore-sager_20260909_efee/implementation.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time opencode plan artifact from 2026-09-09/10; task closed, value expired |
| `dundore-homelab/.opencode/plans/done/docs_validate-banking-app-against-dundore-sager_20260909_efee/specifications.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time opencode plan artifact from 2026-09-09/10; task closed, value expired |
| `dundore-homelab/.opencode/plans/done/feature_audit-banking-app-deployment-vs-spec-hard-gates_20260909_1dcf/implementation.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time opencode plan artifact from 2026-09-09/10; task closed, value expired |
| `dundore-homelab/.opencode/plans/done/feature_audit-banking-app-deployment-vs-spec-hard-gates_20260909_1dcf/specifications.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time opencode plan artifact from 2026-09-09/10; task closed, value expired |
| `dundore-homelab/.opencode/plans/done/feature_centrally-host-banking-app-on-dundore-sager-for-all-devices_20260909_a573/implementation.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time opencode plan artifact from 2026-09-09/10; task closed, value expired |
| `dundore-homelab/.opencode/plans/done/feature_centrally-host-banking-app-on-dundore-sager-for-all-devices_20260909_a573/specifications.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time opencode plan artifact from 2026-09-09/10; task closed, value expired |
| `dundore-homelab/.opencode/plans/done/refactor_anti-drift-direction-for-mbp-qwen3-and-spark-subagents_20260909_2be9/implementation.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time opencode plan artifact from 2026-09-09/10; task closed, value expired |
| `dundore-homelab/.opencode/plans/done/refactor_anti-drift-direction-for-mbp-qwen3-and-spark-subagents_20260909_2be9/specifications.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | one-time opencode plan artifact from 2026-09-09/10; task closed, value expired |
| `dundore-homelab/.opencode/plans/pending/feature_implement-spec-gap-list-and-re-validate-on-dundore-sager_20260909_7a6c/implementation.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 'pending' plan from 2026-09-09/10 still unreconciled 3 months on; work has since moved to helpdesk tickets per AGENTS.md |
| `dundore-homelab/.opencode/plans/pending/feature_implement-spec-gap-list-and-re-validate-on-dundore-sager_20260909_7a6c/specifications.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 'pending' plan from 2026-09-09/10 still unreconciled 3 months on; work has since moved to helpdesk tickets per AGENTS.md |
| `dundore-homelab/.opencode/plans/pending/refactor_adopt-gitops-laws-repo-structure-refactor-redundancy-elimination-secret-hygiene_20260910_f897/implementation.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 'pending' plan from 2026-09-09/10 still unreconciled 3 months on; work has since moved to helpdesk tickets per AGENTS.md |
| `dundore-homelab/.opencode/plans/pending/refactor_adopt-gitops-laws-repo-structure-refactor-redundancy-elimination-secret-hygiene_20260910_f897/specifications.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | 'pending' plan from 2026-09-09/10 still unreconciled 3 months on; work has since moved to helpdesk tickets per AGENTS.md |
| `dundore-homelab/.opencode/plans/pending/refactor_anti-drift-direction-for-mbp-qwen3-and-spark-subagents_20260909_4934/implementation.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **DELETE** | same task as .opencode/plans/done/…_2be9 — one run marked done, the other still pending; contradictory state |
| `dundore-homelab/.opencode/plans/pending/refactor_anti-drift-direction-for-mbp-qwen3-and-spark-subagents_20260909_4934/specifications.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **DELETE** | same task as .opencode/plans/done/…_2be9 — one run marked done, the other still pending; contradictory state |
| `dundore-homelab/docs/2026-11-11-front-door-b612-readability.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-off note sitting in docs/ flat, routed from neither README nor AGENTS, violating the repo's own doc-structure §5 layering (dated records belong in audits/ or ledgers/) |
| `dundore-homelab/docs/2026-11-23-gate-toolchain-pin-raise.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-off note sitting in docs/ flat, routed from neither README nor AGENTS, violating the repo's own doc-structure §5 layering (dated records belong in audits/ or ledgers/) |
| `dundore-homelab/docs/HANDOFF-2026-09-13-fixer-notes.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-off note sitting in docs/ flat, routed from neither README nor AGENTS, violating the repo's own doc-structure §5 layering (dated records belong in audits/ or ledgers/) |
| `dundore-homelab/docs/ledgers/2026-08-20-per-file.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | per-file relevance ledger enumerating a file tree since refactored away — 52 unresolvable paths in the infra ledger alone; the value expired with the tree it catalogued |
| `dundore-homelab/docs/ledgers/2026-08-24-per-file-relevance-infra.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | per-file relevance ledger enumerating a file tree since refactored away — 52 unresolvable paths in the infra ledger alone; the value expired with the tree it catalogued |
| `dundore-homelab/docs/ledgers/2026-08-24-per-file-relevance.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | per-file relevance ledger enumerating a file tree since refactored away — 52 unresolvable paths in the infra ledger alone; the value expired with the tree it catalogued |
| `dundore-homelab/docs/probes/namecheap-403-2026-08-21-23.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-time record living in a user-facing path |
| `dundore-homelab/docs/probes/todo-fast-task-probe-2026-08-24.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-time record living in a user-facing path |
| `dundore-homelab/docs/salvage/dnscontrol-dns-audit-intent-2026-08-24.md` | ⚠️ | ⚠️ | ❌ | ⚠️ | **ARCHIVE** | dated one-time record living in a user-facing path |
| `dundore-homelab/roles/awx_pipeline/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **FIX** | 3 backticked paths resolve to nothing in any of the three repos |
| `dundore-homelab/tests/evidence/audit-functionality-2026-09-13/VERDICT.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/blocker-audit-2026-09-13/VERDICT.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/blocker-audit-2026-09-13/findings.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/bootstrap-vagrant-2026-09-09.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/cold-start-8thgrader-2026-09-14/00-AUDIT.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/command-surface-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/d51-repo-git-audit-2026-09-12.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/d64-teaching-sync-2026-09-13.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/docs-refactor-2026-09-11/findings.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/docs-refactor-2026-09-11/inventory.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/fleet-blueprint-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/kuma-delta-audit-2026-09-12.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/kuma-delta-fix-2026-09-13.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/kuma-rebuild-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/l3-dns-integrity-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/l4-baseline-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/l4-baseline-fix-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/l4-key-truth-2026-09-13.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/l4-make-truth-audit-2026-09-13.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/lab-gate-2026-09-14/00-run-log.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/lab-gate-round3-2026-09-13/00-preflight.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/lab-gate-round3-2026-09-13/99-SUMMARY.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/lab-net-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/lab-net-gate-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/mcp-channels-2026-09-12.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/mcp-channels-audit-2026-09-12.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/mcp-render-fix-2026-09-13/00-SNAPSHOT.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/mcp-render-fix-2026-09-13/10-ACCEPTANCE.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/name-router-conformance-2026-09-11.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/netbox-dev-deploy-2026-09-14/00-verdict.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/netbox-rbac-2026-11-17/README.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/openbao-ceremony-fix-2026-09-13.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/playbook-test-2026-09-14/verdict-table-addendum.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/playbook-test-2026-09-14/verdict-table.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/ruckus-registration-2026-09-14/ruckus-registration.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/uiux-pointerize-audit-2026-09-13.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/tests/evidence/vagrantfile-d15-2026-09-14/report.md` | ⚠️ | ⚠️ | ⚠️ | ⚠️ | **ARCHIVE** | dated evidence pass (Sept 2026) stored under tests/ rather than the docs evidence tree; reachable only via one directory mention in AGENTS.md; frozen per layer-2 doctrine |
| `dundore-homelab/docs/audits/2026-09-13-newcomer-journey/00-GAP-REGISTER.md` | ⚠️ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited; 1 dead link(s) inside the frozen record |
| `dundore-homelab/docs/audits/2026-09-12-uncodified-24h-FIXES.md` | ✅ | ⚠️ | ⚠️ | ✅ | **FIX** | one closed audit cycle split across three sibling files with no index; correctly placed in docs/audits/ but a reader must discover the chain unaided |
| `dundore-homelab/docs/audits/2026-09-12-uncodified-24h-VERDICT.md` | ✅ | ⚠️ | ⚠️ | ✅ | **FIX** | one closed audit cycle split across three sibling files with no index; correctly placed in docs/audits/ but a reader must discover the chain unaided |
| `dundore-homelab/docs/audits/2026-09-12-uncodified-24h.md` | ✅ | ⚠️ | ⚠️ | ✅ | **FIX** | one closed audit cycle split across three sibling files with no index; correctly placed in docs/audits/ but a reader must discover the chain unaided |
| `dundore-homelab/CONTEXT.md` | ✅ | ✅ | ⚠️ | ✅ | **KEEP** | 60 lines — exactly at its §4 budget; law-gate enforces its ≤5-bullet §6 and <2000-char lines |
| `dundore-homelab/docs/audits/2026-09-29-static-analysis-triage.md` | ✅ | ✅ | ⚠️ | ✅ | **FIX** | a distinct document from ahab/docs/audits/2026-09-29-static-analysis-triage.md (~90 alerts/7 classes vs 5 classes) that shares its exact filename and date across repos — rename to disambiguate |
| `dundore-homelab/.opencode/skills/ansible-baseline/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/.opencode/skills/deploy-qwen-dgx/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/.opencode/skills/kuma-monitor/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/.opencode/skills/netbox-sync/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/.opencode/skills/openbao-secrets/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/.opencode/skills/postgres-state/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/.opencode/skills/spark-delegation/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/.opencode/skills/vagrant-lab/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/.opencode/skills/yaml-lint/SKILL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | operational agent skill with a live make/script surface |
| `dundore-homelab/AGENTS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | carries only site-specific rules, defers program law to ../ahab/AGENTS.md, verified ../ahab-config/queue/todo.txt exists; every make target resolves |
| `dundore-homelab/DESIGN-authentik-automation-identity.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | Layer-0 model for the estate: 4-moment task routing, 20/20 cited paths resolve, all 15 documented make targets exist, mutable facts are pointers, honest 'not green' list |
| `dundore-homelab/dns/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/docs/BOOTSTRAP.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/ONBOARDING.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/OPEN-QUESTIONS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/PROMOTIONS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/RUNBOOK-AUTHENTIK-ADMIN.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/RUNBOOK-AUTHENTIK-OUTPOST.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/RUNBOOK-ZAMMAD.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/archive/2026-09-22-context-6-full-note.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | already in docs/archive/ — frozen history, correct placement |
| `dundore-homelab/docs/audits/2026-09-11-blueprint-conformance.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-09-11-queue12.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-09-11-queue7-ci-gate.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-09-12-module-plug-in-audit/findings.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-09-13-gitops-lineage-sweep.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-09-19-gitea-cve-2026-59774.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-10-11-jenkins-dev-prod.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-10-11-readme-state-pass.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-10-29-operator-ux-review.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-11-03-executor-push-verification.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | the strongest prior audit in the estate: claim-by-claim with counts, P0/P1 grading, and its two P0s are verifiably fixed; load-bearing corroboration |
| `dundore-homelab/docs/audits/ci-gate-integrity-2026-09-09.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/functionality-audit-2026-09-16.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/m0-lattice-audit-2026-09-09.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/opencode-key-rollout-2026-08-24.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/pre-refactor-reconcile-2026-10-02.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/00-index.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/01-ahab.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/02-homelab.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/03-dnscontrol.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/04-sites.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/05-banking.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/06-context.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/07-estate.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/refactor-drift-2026-09-11/FEEDBACK-LOOP.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/audits/secrets-inventory-2026-08-21.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | dated evidence in its lawful layer-2 home (docs/audits\|plans) per doc-structure §5 — frozen, superseded by a newer dated file, never edited |
| `dundore-homelab/docs/mcp-channels.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/standards/apple-design-bar-2026-11-09.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | law/canon file: the dated suffix is a canon-version stamp, not an expiry, per doc-structure §5 layer 2 |
| `dundore-homelab/docs/standards/awx-dryrun-approval-gate-2026-11-01.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | law/canon file: the dated suffix is a canon-version stamp, not an expiry, per doc-structure §5 layer 2 |
| `dundore-homelab/docs/standards/doc-structure-2026-08-23.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | the canonical layering law (§5 Layer 0/1/2, one-fact-one-owner) and §6 states honestly which rules no gate enforces; ahab has no equivalent |
| `dundore-homelab/docs/standards/gitops-2026-09-10.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | verified against the Makefile and tree; prior audit's P0 (unpinned pip install at ONBOARDING:78, local.yml converge path) is fixed — ONBOARDING:79 now uses make gate-venv and pins uptime-kuma-api==1.2.1 |
| `dundore-homelab/docs/standards/gitops-canon-verbatim-2026-09-10.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | law/canon file: the dated suffix is a canon-version stamp, not an expiry, per doc-structure §5 layer 2 |
| `dundore-homelab/idp/idp-DIRECTIONS.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | deliberately minimal agent-context cards ('Those few lines are your whole context') — thinness is the design, and the idp-wt worktree is live |
| `dundore-homelab/idp/idp-MODEL.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | deliberately minimal agent-context cards ('Those few lines are your whole context') — thinness is the design, and the idp-wt worktree is live |
| `dundore-homelab/idp/idp-PLAN.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | deliberately minimal agent-context cards ('Those few lines are your whole context') — thinness is the design, and the idp-wt worktree is live |
| `dundore-homelab/idp/idp-QUEUE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | deliberately minimal agent-context cards ('Those few lines are your whole context') — thinness is the design, and the idp-wt worktree is live |
| `dundore-homelab/idp/idp-STATE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | deliberately minimal agent-context cards ('Those few lines are your whole context') — thinness is the design, and the idp-wt worktree is live |
| `dundore-homelab/mcp/uptime_kuma/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/mcp/wan_truth/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/roles/banking_app/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/roles/budget/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/roles/chrony/UPSTREAM.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/roles/tailscale_sidecar/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/roles/www_auth_outpost/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
| `dundore-homelab/tests/fixtures/license-map/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | test fixture, not prose documentation — load-bearing for rot-scan/license-map tests |
| `dundore-homelab/tests/fixtures/license-map/bad/ahab/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | test fixture, not prose documentation — load-bearing for rot-scan/license-map tests |
| `dundore-homelab/tests/fixtures/license-map/clean/ahab/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | test fixture, not prose documentation — load-bearing for rot-scan/license-map tests |
| `dundore-homelab/tests/fixtures/license-map/clean/dundore-homelab/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | test fixture, not prose documentation — load-bearing for rot-scan/license-map tests |
| `dundore-homelab/tests/fixtures/license-map/clean/geekend/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | test fixture, not prose documentation — load-bearing for rot-scan/license-map tests |
| `dundore-homelab/tests/fixtures/license-map/clean/template/README.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | test fixture, not prose documentation — load-bearing for rot-scan/license-map tests |
| `dundore-homelab/tests/fixtures/rot-scan/bad/docs/GUIDE.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | test fixture, not prose documentation — load-bearing for rot-scan/license-map tests |
| `dundore-homelab/ui-ux.md` | ✅ | ✅ | ✅ | ✅ | **KEEP** | no mechanical defect found; routed correctly and current |
### 2.3 dundore-dnscontrol — DNS-as-code (1 file)
| File | A | B | C | D | Verdict | Reason |
|---|---|---|---|---|---|---|
| `dundore-dnscontrol/README.md` | ❌ | ⚠️ | ⚠️ | ⚠️ | **REWRITE** | 'cp creds.json.example creds.json' fails — creds.json.example does not exist; README's creds JSON omits the "TYPE": "NAMECHEAP" key the working creds.json carries; documents `brew install dnscontrol` and raw `dnscontrol preview\|push` while the repo actually ships preview.sh/push.sh running ghcr.io/stackexchange/dnscontrol in Docker (0 mentions); 0 mentions of ahab/homelab/tier, so the sole doc of repo 3 never says how it fits the modular system; last touched 2026-08-18 |
---

## 3. Detailed findings

Only files graded `warn` or `fail` appear here. Each finding quotes the claim, then the check that
contradicts or confirms it. Findings are grouped because most are systemic — one cause, many files.

### 3.1 `ahab.conf`: a phantom authority (criterion A — fail)

**Claim** — `ahab/DEVELOPMENT_RULES.md:103`, the file `AGENTS.md` designates as binding:

> `9. **Single Source of Truth (DRY)** - Data lives in ONE place only (ahab.conf)`

and lines 310-313:

> `- All configuration in `ahab.conf` (versions, packages, settings)`
> `- Vagrantfile reads from `ahab.conf` (never hardcodes)`
> `- Makefile reads from `ahab.conf` (never hardcodes)`
> `- Scripts read from `ahab.conf` (never hardcodes)`

plus 318, 320, 376, 379, 380, 415 (`Single config: `ahab.conf``) and 455
(`` `ahab.conf` - Configuration (single source of truth) ``).

**Check**

```
$ find . -name 'ahab.conf' -not -path './.git/*'
docs/audits/AHAB_CONF_AUDIT_2025-12-08.md      # an audit *document*, not the file
$ git log --all --oneline -- ahab.conf
                                              # empty: never tracked in any branch
$ ls /home/wdundore/git/ahab.conf             # the ../ path the code actually reads
ABSENT
```

**The inversion.** The code does not fail without it — it degrades into exactly what the rules
forbid:

```ruby
# ahab/Vagrantfile:10-12
config_file = File.expand_path('../ahab.conf', __dir__)
config = {}
return config unless File.exist?(config_file)     # -> caller falls back to literals
# ahab/Vagrantfile:36   os = config['DEFAULT_OS'] || 'fedora'
```

`ahab/Makefile:4` carries the same claim as a comment — `# Single source of truth: ahab.conf` — and
the Makefile contains **no** code reading it (`grep -n 'ahab.conf' Makefile` → line 4 only). Other
code with the same phantom dependency: `scripts/clean-unused-boxes.sh:23`
(`AHAB_CONF="../ahab.conf"`), `scripts/audit-self.sh:56`, `scripts/audit-unused-files.sh:26`,
`scripts/ci/check-duplicate-config.sh:94,104`.

**Also in this cluster:** `DEVELOPMENT_RULES.md:455` lists `PRIORITIES.md` under **Files**, but
`DOCUMENTATION_MAP.md:38` records `REMOVED 2026-09-28: PRIORITIES.md does not exist`. And
`ahab/audit/README.md:78` advertises that the audit tool
"Verifies Single Source of Truth (ahab.conf usage)" — a gate validating a file that has never existed.

**Verdict:** `REWRITE` `DEVELOPMENT_RULES.md`; `FIX` `TESTING.md`, `audit/README.md`. The rules file
is 2025-12 vintage (last commit `2026-09-11`, in the *"docs(m7): wave 1 fossil archive — 45
time-capsule docs (2025-12 era)"* commit) that archived its neighbours and left itself behind as
"canonical".

### 3.2 `docs/DOCUMENTATION_MAP.md` — the map contradicts itself and points at the retired set

**Claim** (line 30, its own row):

> `| **Configuration** | REMOVED 2026-09-28: ahab.conf does not exist — config lives in inventory/group_vars/ and role defaults | … |`

**Contradicting instruction in the same file** — `grep -n 'ahab.conf' docs/DOCUMENTATION_MAP.md`:

```
100:   - Always read from ahab.conf
183: **Flow**: ahab.conf → All files that read it
186: 1. Update ahab.conf (single source of truth)
187: 2. All files automatically current (they read from ahab.conf)
190: **Never**: Hardcode values that should be in ahab.conf
200: - [ ] Verify no hardcoded values (should be in ahab.conf)
273: source ahab.conf
```

**Rows naming archived files as authoritative** — against `README.md` ("`docs/archive/` is the
retired set… go to the live doc for truth") and `AGENTS.md` ("History is not authority"):

```
37: | **Work Queue**       | docs/archive/2026-09/QUEUE.md          | …
39: | **Improvements**     | docs/archive/2026-09/IMPROVEMENTS.md   | …
48: | **Executive Summary**| docs/archive/2026-09/EXECUTIVE_SUMMARY.md | …
```

**Coverage** — occurrences inside the map: `BLUEPRINT` 1, `docs/learn` 1, `SPEC.md` 0, `AGENTS` 0,
`GLOSSARY` 0, `PLATFORM` 0, `UI-UX` 0, `NETWORK_SWITCHES` 0. Header:
`**Last Updated**: December 8, 2025`.

**Verdict:** `REWRITE`. It cannot be deleted — `README.md` routes "asking which doc owns a fact" to
it — but it must be rebuilt against the current layer model. README already concedes the problem
("2025-12 vintage: some rows still name archived paths, and that drift is its own D-register debt");
this audit quantifies it.

### 3.3 Module system: three live docs, zero implementation, a failing flagship command

**Claim** — `ahab/docs/MODULE_ARCHITECTURE.md:196,222`:

> `mkdir ahab/modules/apache` … `vim ahab/modules/apache/module.yml`

**Claim** — `ahab/ABOUT.md:11`:

> `**Our Commitment**: Every build produces a working `docker-compose.yml` file. This file is proof.`

**Check**

```
$ ls -A modules/            -> 0 entries
$ ls -A config-roles/       -> 0 entries
$ find . -name 'module.yml' -not -path './.git/*'   -> (nothing)
$ python3 scripts/generate-docker-compose.py apache
Loading modules from: /home/wdundore/git/ahab/modules
  ✗ Error: Module apache not found at /home/wdundore/git/ahab/modules/apache/module.yml
(exit 0)                                    # <-- prints an error, exits 0
$ grep -c 'status: planned' MODULE_REGISTRY.yml -> 10 ; other statuses -> 0
$ cat .gitmodules -> modules = ahab-modules.git ; config-roles = ahab-config.git
```

`ahab/README.md` states this honestly ("the module system is **intent only**… `make install
MODULES=<x>` cannot yet do what it sounds like"). The three live module docs do not — they read as a
usable feature. The exit-0-on-error is a second-order defect: ahab's own law (**D-39**) is that
failure must be loud, and the Makefile was fixed to exit 2 on unknown targets for precisely this
reason (`README.md` §Run it; `Makefile:360-363`).

**Verdict:** `ARCHIVE` `docs/MODULE_ARCHITECTURE.md`, `docs/developer/MODULE_SYSTEM.md`,
`docs/developer/MODULE_FRAMEWORK.md`; keep the intent where it already lives correctly —
`MODULE_REGISTRY.yml` and the README §Layout row.

### 3.4 The logo boilerplate: 61 of 67 references dead

**Forms in use** (`grep -rhoE '\]\([^)]*ahab-logo[^)]*\)' | sort | uniq -c`):

```
36 ](docs/images/ahab-logo.png)      20 ](../docs/images/ahab-logo.png)
 5 ](ahab/docs/images/ahab-logo.png)  4 ](../../docs/images/ahab-logo.png)
 2 ](https://raw.githubusercontent.com/waltdundore/ahab/prod/…)
```

**The file exists** (`ahab/docs/images/ahab-logo.png`, 158,125 bytes) — so this is purely depth:

| Referenced form | from repo root | from `docs/` | from `docs/audits/` |
|---|---|---|---|
| `docs/images/ahab-logo.png` | ✅ | ❌ | ❌ |
| `../docs/images/ahab-logo.png` | ❌ | ✅ | ❌ |

`ahab/ABOUT.md:3` uses the third form from the repo root — `![Ahab Logo](ahab/docs/images/ahab-logo.png)`
— which needs the *parent* of the repo. Only 6 of 67 resolve (`BRANCHING_STRATEGY.md`,
`CHANGELOG.md`, `TESTING.md`, `config/README.md`, and two raw-URL forms in `FROZEN.md` and the
archived README). **61 dead**, across ~40 live files.

### 3.5 Empty tracked files (criterion A/B/C/D — fail)

Eleven tracked `.md` files are **0 bytes / 0 lines**. Six are live:

| File | Note |
|---|---|
| `ahab/docs/BRANDING_STANDARDS.md` | cited by 3 other docs |
| `ahab/docs/ERROR_MESSAGE_GUIDELINES.md` | cited by 2 other docs |
| `ahab/docs/cybersecurity/ZERO_TRUST_DEVELOPMENT.md` | sole occupant of its directory |
| `ahab/docs/developer/DOCKER_MODULE_SYSTEM.md` | a "pointer stub" that is not a pointer |
| `ahab/docs/developer/TEST_PROMOTION.md` | ditto |
| `ahab/roles/php/README.md` | `roles/php` is a live role with templates |

Five more sit in `docs/archive/` (`ACCOUNTABILITY.md`, `2026-09/STANDARDS_DATA_GOVERNANCE.md`,
`2026-09/TASK_15.2_COMPLETION_SUMMARY.md`, `2026-09/docs/development/DOCKER_MODULE_SYSTEM.md`,
`2026-09/docs/development/TEST_PROMOTION.md`). `AGENTS.md`'s claim that `docs/developer/` holds
"pointer stubs" is doubly wrong here: an empty file redirects nobody.

### 3.6 `docs/developer/` duplicates and `AGENTS.md`'s false contract

**Claim** — `ahab/AGENTS.md`:

> The binding rules for every contribution are in [DEVELOPMENT_RULES.md](DEVELOPMENT_RULES.md) —
> the root copy is canonical; the files under `docs/developer/` are pointer stubs, not rules.

**Check**

| File | Lines | Actually |
|---|---|---|
| `developer/DEVELOPMENT_RULES.md` | 5 | ✅ true pointer stub — and its embedded `sha256 b76115e5…bdc789` **matches the canonical file exactly** |
| `developer/DEVELOPMENT_RULES_ANSIBLE_CONTROL.md` | 5 | ✅ true pointer stub |
| `developer/BRANCHING_STRATEGY.md` | 184 | ❌ full body |
| `developer/MODULE_SYSTEM.md` | 464 | ❌ full body |
| `developer/MODULE_FRAMEWORK.md` | 431 | ❌ full body |
| `developer/DOCKER_MODULE_SYSTEM.md` | 0 | ❌ empty, not a pointer |
| `developer/TEST_PROMOTION.md` | 0 | ❌ empty, not a pointer |

`diff ahab/BRANCHING_STRATEGY.md ahab/docs/developer/BRANCHING_STRATEGY.md` → **3 lines**, entirely
the logo line. So the two branching docs are substantively identical, and neither is marked as the
canonical one. The two real stubs prove the pattern the project wants; three files just never got
converted. `AGENTS.md` also cites `dundore-homelab/.opencode/skills/spark-delegation/` — that path
exists but only as `../dundore-homelab/…` from ahab, and it names `spark-builder` / `spark-auditor`,
tooling names carried forward from the pre-`pi` harness.

**Verdict:** `MERGE-INTO` the root `BRANCHING_STRATEGY.md`; convert the three bodies to the stub
form the two real stubs already use; `FIX` `AGENTS.md`'s sentence and path, and its stale
"A sweep is coming now (queue 15)" prospective voice in a live contract.

### 3.7 Mis-dated and doubled session records

`ahab/docs/SESSION_SUMMARY_2024-12-08.md` — filename says **2024**, H1 says:

> `# Development Session Summary - December 8, 2025`

It and `SESSION_SUMMARY_2025-12-08.md` (`# Session Summary - December 8, 2025`) narrate the **same
day**. The 2024-named file also carries 6 unresolvable paths, including
`docs/DRY_FIX_WEB_CONTENT.md`, which now lives at `docs/archive/2026-09/docs/DRY_FIX_WEB_CONTENT.md`.

The wider cluster: 12 `*_2025-12-08.*` files plus 3 `SESSION_SUMMARY_*` live flat in `ahab/docs/`,
all last touched `2025-12-11`. Their register voice is explicit — `SESSION_SUMMARY_2025-12-08.md`
opens `**Duration**: Full day session` and self-grades `**Grade**: A (Excellent)`. Criterion B names
this directly: author history, not reader task.

### 3.8 `homelab/todo.md` — budget breach with an enforcement gap

**Law** — `docs/standards/doc-structure-2026-08-23.md` §4 (Acceptance, I-03 step g):

> `- CONTEXT.md ≤ 60 lines` … `- todo.md ≤ 400 lines` … `- every line < 2000 chars`

**Check**

```
CONTEXT.md : 60 lines ✅   longest line 1,486 ✅
todo.md    : 639 lines ❌ (60% over)   longest line 4,802 ❌   1 line ≥2000 chars
bin/law-gate.sh:93  awk 'length>=2000{c++} END{print c+0}' CONTEXT.md   # CONTEXT.md only
```

`law-gate.sh:89` even labels itself `"doc-structure budget (CONTEXT §6 ≤5 lines, any line <2000
chars)"` — it enforces the CONTEXT half. `todo.md` is therefore both over budget and unchecked, and
at 152,886 bytes it is the largest single text payload in the estate.

### 3.9 `homelab/docs/REFERENCE.md` — 88 KB of self-declared stale copy

**Claim** (its own header):

> `SUPERSEDE (2026-10-17): README.md is the entry doc and wins wherever the two disagree. Most of the body below is verbatim pre-2026-09-11 README copy … Anything not re-confirmed against roles/, playbooks/, .github/, or Makefile is history, not status.`

and inside the body it preserves a list of claims it knows are false —
`pipeline-run` ("**gone** … deleted on 2026-08-24 in `1b8f589`"), `data/flame -> ../../flame`
("**does not exist**"), `secrets/vault.yml` "TRACKED in git" ("**does not exist**").

866 lines / 88,483 bytes; `AGENTS.md` lists it as authority #4; `README.md` routes §3/§5/§6/§8/§9/§10
of it. The file is honest, which is why this is `REWRITE` and not `ARCHIVE`: the sections README
depends on are load-bearing, so the fix is to prune to the re-confirmed content and archive the rest,
not to retire it.

### 3.10 `dundore-dnscontrol/README.md` — the only doc in repo 3

| Claim | Check |
|---|---|
| `cp creds.json.example creds.json` | `creds.json.example` **MISSING**; repo holds `creds.json`, `dnsconfig.js`, `preview.sh`, `push.sh`, `preview` |
| README's creds JSON = `{apikey, apiuser}` | working `creds.json` also carries `"TYPE": "NAMECHEAP"` |
| `brew install dnscontrol`, then `dnscontrol preview` / `dnscontrol push` | repo's own wrappers run `docker run --rm -it -v "$(pwd):/dns" ghcr.io/stackexchange/dnscontrol preview`; **0 mentions** of `preview.sh`/`push.sh` in the README |
| (nothing about the modular system) | `grep -niE 'ahab\|homelab\|tier\|module\|fleet' README.md` → **0 hits** |

Positive: `creds.json` is correctly gitignored (`.gitignore:4`) and untracked. `brew`-only
instructions on a Linux control node is a criterion-B failure — no Linux or Docker path for the
route the repo itself takes.

### 3.11 Unresolvable backticked paths (257 in live docs)

Cross-checked so the finding is not an artifact: a token counts only if it resolves in **none** of
the three repos, the estate root, and is not a placeholder. Top live offenders:
`docs/ledgers/2026-08-24-per-file-relevance-infra.md` (52), `todo.md` (11), `ahab/BLUEPRINT.md` (11),
`docs/ledgers/2026-08-20-per-file.md` (10), `docs/development/SHELL_LIBRARY_MIGRATION_CHECKLIST.md` (8).

Two distinct causes, and they need different fixes:

- **Genuinely dead.** `ahab/docs/development/SHELL_*.md` cite `scripts/lib/colors.sh` and
  `scripts/lib/shell-common.sh`; `scripts/lib/` holds 18 files and neither of those is among them.
  The ledgers enumerate a file tree since refactored away.
- **Unqualified cross-repo.** `BLUEPRINT.md` cites `aitora/audit.md`, `app/telemetry.py`,
  `tools/backup.py`, `ahab-secrets/scripts/setup-secrets.sh`, `playbooks/site.yml`,
  `template/CONTEXT.md`, `group_vars/network.yml`, `host_vars/d701.yml`. Several name estate repos
  absent from this checkout (`aitora`, `geekend`, `ahab-secrets` — `ls /home/wdundore/git` shows
  none); two (`group_vars/network.yml`, `host_vars/d701.yml`) exist only as
  `dundore-homelab/inventory/…`; `playbooks/site.yml` matches only a **test fixture**. Not fabrication,
  but a reader cannot open any of them and the doc never says which repo owns them. `secrets/vault.yml`
  is *correctly* recorded by BLUEPRINT itself as a defect ("`secrets/vault.yml` claimed tracked but
  `secrets/` absent"), which is the model for how the others should read.

### 3.12 Dated one-offs in user-facing paths (homelab)

Three files sit flat in `docs/`, routed from neither `README.md` nor `AGENTS.md`, and violate the
repo's own §5 layering (dated records belong in `docs/audits/`, `docs/ledgers/`, `docs/probes/`):
`docs/2026-11-11-front-door-b612-readability.md` (214L), `docs/2026-11-23-gate-toolchain-pin-raise.md`
(75L), `docs/HANDOFF-2026-09-13-fixer-notes.md` (135L — by title, an expired handoff note).

`tests/evidence/` (37 files, 724 KB) is the inverse problem: legitimately frozen evidence, but stored
under a **code** directory and reachable only through one directory mention in `AGENTS.md`. Doctrine
§1 puts evidence in `docs/`.

`.opencode/plans/` holds 14 plan artifacts from 2026-09-09/10, including the same task twice with
contradictory state — `refactor_anti-drift-…-subagents_20260909_2be9/` under `done/` and
`refactor_anti-drift-…-subagents_20260909_4934/` under `pending/`. Three "pending" plans have sat
unreconciled for ~3 months while `AGENTS.md` says assigned work now arrives as helpdesk tickets.

### 3.13 One closed audit cycle split across three files, undiscoverably

`docs/audits/2026-09-12-uncodified-24h.md` (sweep) → `-VERDICT.md` ("spark-auditor re-measurement")
→ `-FIXES.md` ("fixer response to `…-VERDICT.md`"). Correctly placed and each has a distinct role,
but nothing indexes the chain: a reader must open all three to learn the outcome. Same shape in
`docs/audits/refactor-drift-2026-09-11/` (8 files with a `00-index.md`, which is the right pattern —
apply it to the flat cases).

### 3.14 Honest handling worth crediting

So this audit is not read as blanket criticism, these files were checked and **hold up**:

- `ahab/README.md` — every line-numbered claim verified exactly: `Makefile:11` `-include
  docs/development/Makefile.safety`; `Makefile.safety:26-28` `git add -A` / `commit` / `tag`;
  `:33-42` unguarded `git reset --hard`; `roles/apache/tasks/main.yml:60` the
  `raw.githubusercontent.com/waltdundore/…` fetch; `inventory/dev/raspberry-pi.yml:12`
  `ansible_user: wdundore`; `playbooks/deploy-workstation.yml:15` `waltdundore/ahab.git`;
  `MODULE_REGISTRY.yml:38` "catalog intent"; `scripts/record-test-pass.sh:11`. Its
  "bare `make` resolves to `checkpoint`" warning was re-confirmed by `make -n`, and
  `public_www_content → ../waltdundore.github.io/` is indeed a dangling tracked symlink.
- `dundore-homelab/README.md` + `AGENTS.md` — 20/20 cited paths, 15/15 `make` targets,
  `../ahab-config/queue/todo.txt` real, and the law is compiled into gates.
- Prior-audit closure: `2026-11-23-human-docs-audit.md` F1 (unpinned `pip install` at
  `ONBOARDING:78`) is **fixed** — `ONBOARDING.md:79` now runs `make gate-venv` and `:84` pins
  `uptime-kuma-api==1.2.1`. F2 (`local.yml` ansible-pull presented as a live converge path) is
  resolved — `local.yml` is absent and `gitops-2026-09-10.md:52` no longer cites it as current.
- `make ui` and the license are handled correctly: `docs/NETWORK_SWITCHES.md:182,435` states plainly
  there is **no** `ui` target and it exits 2; the CC BY-NC → Apache-2.0 change is recorded
  consistently in `BLUEPRINT.md:303`, `SPEC.md:227`, `CHANGELOG.md:72`, and
  `docs/audits/CLAIMS_VERIFICATION.md:190,196`. `ahab/LICENSE` is verbatim Apache-2.0.
- `dundore-homelab/idp/` — five 7-24 line files that are thin **on purpose**
  (`idp-DIRECTIONS.md`: "Those few lines are your whole context"), with a live `idp-wt` worktree
  behind them. Correct progressive disclosure.

---

## 4. Duplication map

Each cluster with the proposed canonical file. "Canonical" = the one file to edit; all others become
pointer stubs in the form `docs/developer/DEVELOPMENT_RULES.md` already uses (which is verifiable —
its embedded sha256 matches the target).

| # | Cluster | Files | Propose canonical | Basis |
|---|---|---|---|---|
| D1 | **Branching strategy** | `ahab/BRANCHING_STRATEGY.md` (186L) · `ahab/docs/developer/BRANCHING_STRATEGY.md` (184L) | **root** `BRANCHING_STRATEGY.md` | `diff` = 3 lines, only the logo line; root is linked from README §Invariants |
| D2 | **Development rules** | root `DEVELOPMENT_RULES.md` (489L, canonical) · `developer/DEVELOPMENT_RULES.md` (5L stub) · `developer/DEVELOPMENT_RULES_ANSIBLE_CONTROL.md` (5L stub) | **root** — already correct; extend the same stub form to D1 and D3 | stubs exist, hash-verified |
| D3 | **Module system** | `docs/MODULE_ARCHITECTURE.md` 333L · `developer/MODULE_SYSTEM.md` 464L · `developer/MODULE_FRAMEWORK.md` 431L · `docs/archive/module-system/` 5 files ≈2,600L · `MODULE_REGISTRY.yml` | **`MODULE_REGISTRY.yml`** + one stub; archive the prose | `modules/` empty; generator errors; registry is where intent is already machine-readable |
| D4 | **2025-12 fix/session records** | 12 × `docs/*_2025-12-08*.md` + 3 × `docs/SESSION_SUMMARY_*` (≈2,700L) | **no canonical** — `docs/archive/2025-12/`, one 10-line index | self-narrating session records; `SESSION_SUMMARY_2024-12-08.md` is a mis-dated twin of the 2025 file |
| D5 | **2025-12 doc audits** | `docs/audits/{DOCUMENTATION_AUDIT,DOCUMENTATION_DRY_AUDIT,DRY_AUDIT,AHAB_CONF_AUDIT}_2025-12-08.md`, `PLAYBOOK_AUDIT.md`, `STRUCTURE_AUDIT.md`, `CLAIMS_VERIFICATION.md` (≈3,000L) | **`dundore-homelab/docs/audits/2026-11-23-human-docs-audit.md`** is the current doc-state record | they audit the doc set retired in the 2026-09-11 restructure |
| D6 | **Promotions** | `ahab/docs/PROMOTIONS.md` (25L, 2026-09-29) · `dundore-homelab/docs/PROMOTIONS.md` (99L, 2026-11-17) | **homelab** copy | newer, routed from homelab README; ahab copy unreferenced |
| D7 | **Empty files** | 11 files at 0 bytes | — (delete; if the topic is live, write it) | documents nothing, indexed anyway |
| D8 | **Byte-identical archived pair** | `docs/archive/2026-09/docs/architecture/ABOUT.md` · `ABOUT_ANSIBLE_CONTROL.md` (md5 `48748ee43cea` both) | keep `ABOUT.md` | identical bytes, same directory |
| D9 | **Same name, different repos** | `ahab/docs/audits/2026-09-29-static-analysis-triage.md` (47L, 5 alert classes) · `dundore-homelab/docs/audits/2026-09-29-static-analysis-triage.md` (340L, ~90 alerts, 7 classes) | rename each `<repo>-static-analysis-triage-2026-09-29.md` | distinct documents; identical path+name is a navigation trap for agents |
| D10 | **Vendor shadow copy of ahab** | `dundore-homelab/.ansible/roles/chrony/chrony/**` — 157 `.md`, 6 already differing from `ahab/docs` | delete the stray tree | gitignored, untracked, counterfeits tier-1 docs |
| D11 | **`.opencode/plans`** | 14 artifacts, incl. `…_2be9` in `done/` and `…_4934` in `pending/` for one task | archive `done/`; delete the duplicate `pending/` pair; reconcile the rest into helpdesk | `AGENTS.md`: assigned work arrives as tickets, not `todo.md`/plans |
| D12 | **Split audit chains** | `2026-09-12-uncodified-24h{,-VERDICT,-FIXES}.md` | keep all three + add `00-index.md` (pattern already proven in `refactor-drift-2026-09-11/`) | outcome only readable by opening three files |
| D13 | **Doc-structure law, one home for all three repos** | law lives only in `dundore-homelab/docs/standards/doc-structure-2026-08-23.md` | promote to **`ahab/docs/standards/doc-structure.md`**; site repos point up | tier-1 owns env-agnostic law (BLUEPRINT §Portability: "if no, it belongs in ahab"); this is why ahab's tail rotted |

---

## 5. Proposed target structure

Built on the estate's own law, not a new one: `docs/standards/doc-structure-2026-08-23.md` §5
(Layer 0 router → Layer 1 working depth → Layer 2 dated records) and §4 ("one fact, one owner;
everywhere else POINTS"). The three repos converge on **one shape**, because tier-1 owning the
env-agnostic law is the whole premise of the 3-tier split.

### 5.1 ahab — tier-1 control repo

```
ahab/
├── README.md                    Layer 0 ROUTER — cut 142→~60 lines: keep the tier table, the
│                                "bare make == checkpoint" warning, Safe-vs-mutating, the branch
│                                table. Move §Layout/§Verify detail down; drop inlined D-register prose
├── START_HERE.md                Layer 0, human door — keep; change the 3 absolute GitHub URLs to
│                                ../dundore-homelab/… relative paths so cold clones resolve
├── AGENTS.md                    Layer 0, machine door — fix the "pointer stubs" sentence, prefix
│                                ../ on the spark-delegation path, drop "a sweep is coming (queue 15)"
├── BLUEPRINT.md                 authority — add a repo column to D-register path citations (§3.11)
├── SPEC.md                      authority (design)              CHANGELOG.md   license/decision log
├── DEVELOPMENT_RULES.md         REWRITE — remove all 13 ahab.conf orders; state where config
├── BRANCHING_STRATEGY.md        canonical (D1)
│
├── docs/
│   ├── DOCUMENTATION_MAP.md     REWRITE as a pure altitude index: one row per fact-type →
│   │                            owner. No guidance prose, no archived paths (that is what caused
│   │                            the drift), ≤120 lines
│   ├── GLOSSARY.md  PLATFORM.md  PEDAGOGY.md  UI-UX.md  STANDARDS.md   (reference, keep)
│   ├── standards/               NEW — home of the promoted doc-structure law (D13), plus
│   │   └── doc-structure.md     ahab/docs/STANDARDS.md split: code standards vs doc standards
│   ├── guides/                  NEW task guides, one task each:
│   │   ├── prerequisites.md     (from docs/PREREQUISITES.md)
│   │   ├── production-setup.md  (from docs/PRODUCTION_SETUP.md, 921L → prune to the working path)
│   │   ├── production-deployment.md · release-checklist.md · secrets.md
│   ├── reference/               deep reference, linked from guides:
│   │   ├── security-model.md    (SECURITY_MODEL.md)
│   │   ├── security-cia-triad.md (1,114L — split: threat model / controls / evidence)
│   │   ├── network-switches.md  (NETWORK_SWITCHES.md; NETWORK_SWITCH_CREDENTIALS.md's 600L folds in
│   │   │                        — two files, one subject, one of them named "credentials")
│   │   ├── shared-libraries.md  (SHARED_LIBRARIES_GUIDE.md + docs/development/SHELL_COMMON_* merged)
│   │   └── stig-compliance/     ANSIBLE_STIG_COMPLIANCE.md + DOCKER_STIG_COMPLIANCE.md
│   ├── learn/                   keep as-is (module-0-bootstrap.md + README.md — correct shape)
│   ├── architecture/            keep SPECIFICATIONS-era; SAFETY_AUDIT.md moves to evidence/
│   ├── audits/                  CURRENT audits only; the 7 × 2025-12 files → archive (D5);
│   │   └── 2026-12-01-DOCUMENTATION_AUDIT.md   (this file)
│   ├── state/                   keep append-only, keep the "not authoritative" label
│   └── archive/
│       ├── 2025-12/             NEW — the 12 *_2025-12-08* + 3 SESSION_SUMMARY_* + docs/audits'
│       │                         2025-12 set + module-system/ (D3, D4, D5) + one INDEX.md
│       └── 2026-09/             unchanged (56 files, correctly frozen)
├── scripts/  playbooks/  roles/  inventory/  config/  tests/
│   └── README.md                leaf READMEs stay, but each must state its own make/CLI surface;
│                                roles/php/README.md deleted (empty) or written
└── MODULE_REGISTRY.yml          canonical module intent (D3) — the prose that contradicted it retires
```

**Removed from ahab/docs/ flat:** every dated record (12 + 3), every empty file (4),
`FROZEN.md` → `docs/archive/2026-09/` (it is a frozen ex-README, and its CC BY-NC badge currently
renders as a live claim).

### 5.2 dundore-homelab — tier-2 site repo

```
dundore-homelab/
├── README.md        Layer 0 — unchanged; this is the model the other repos copy
├── AGENTS.md        Layer 0 — unchanged
├── CONTEXT.md       60 lines, at budget — unchanged
├── todo.md          REWRITE → enforce ≤400 lines; either extend law-gate.sh:93 to read todo.md or
│                    move the long tail into docs/ledgers/ and leave Now + class headers
├── DESIGN-authentik-automation-identity.md   keep (current, 2026-11-30)
├── ui-ux.md         14 lines — fold into docs/ or point at ahab/docs/UI-UX.md (one owner)
│
├── docs/
│   ├── ONBOARDING.md   REFERENCE.md    ← Layer 1
│   │                     REFERENCE.md REWRITES: prune to re-confirmed sections, archive the
│   │                     verbatim pre-2026-09-11 README copy it itself flags as non-status
│   ├── BOOTSTRAP.md  RUNBOOK-AUTHENTIK-ADMIN.md  RUNBOOK-AUTHENTIK-OUTPOST.md  RUNBOOK-ZAMMAD.md
│   ├── OPEN-QUESTIONS.md  PROMOTIONS.md  mcp-channels.md          (keep — all verified)
│   ├── standards/    law files — unchanged, incl. doc-structure until it is promoted to ahab (D13)
│   ├── audits/       31 dated records — keep in place (lawful layer 2); add 00-INDEX.md listing
│   │                 each chain (D12) and rename the two same-named static-analysis files (D9)
│   ├── ledgers/      → archive (the tree they enumerate no longer exists; 52 dead paths in one)
│   ├── probes/  salvage/   → archive/2026-08/ (dated one-offs, value expired)
│   ├── plans/        keep current plans only; homarr-front-door-2026-11-14.md (842L/70KB) → split
│   │                 decision / design / evidence so an agent pays for one, not 70 KB
│   ├── evidence/     NEW — receives tests/evidence/ (37 files, 724 KB): doctrine §1 puts evidence
│   │                 under docs/, and it is currently reachable only through one directory mention
│   └── archive/      + the 3 flat dated notes (front-door-b612, gate-toolchain-pin-raise, HANDOFF)
│
├── idp/              five minimal context cards — unchanged (deliberate, live)
├── roles/<name>/README.md   5 of 38 roles have one; keep the 5, and let REFERENCE §3 own the map
│                            rather than backfilling 33 files
├── mcp/*/README.md   keep (fleet_state, uptime_kuma, wan_truth — live channels)
├── dns/README.md     keep; cross-link to the dundore-dnscontrol repo (see §5.3)
├── tests/            code + fixtures only, after evidence/ moves out
└── .opencode/
    ├── skills/       9 SKILL.md — keep, they are operational
    └── plans/        archive done/, delete the contradictory duplicate (D11), reconcile pending → tickets
```

### 5.3 dundore-dnscontrol — DNS-as-code

One file cannot be a tree, so the target is one **correct** router plus the depth it needs:

```
dundore-dnscontrol/
├── README.md        REWRITE as Layer 0 router (~80 lines): what this repo is, that it is the tier-2
│                    DNS zone for the estate, the working command (`./preview.sh`, then `push.sh`
│                    or the Docker one-liner the scripts wrap), credentials setup that matches the
│                    repo (add the missing creds.json.example; include "TYPE": "NAMECHEAP"),
│                    links to homelab's dns/README.md and the make dns-preview read-only path
├── creds.json.example   NEW — the file the README already promises (no values; keys only)
└── docs/
    ├── workflow.md      preview → review diff → operator-gated push → dig NS verification
    └── records.md       the naming law and record classes (BLUEPRINT D-21/D-24 own the debt rows)
```

### 5.4 Cross-repo entry-point coherence (the brief's final question)

**How the modular system is described today:**

- `ahab/README.md` and `START_HERE.md` describe the 3-tier split accurately, and the ASCII tier
  diagram in `START_HERE.md` is the clearest statement of the contract in the estate. Both correctly
  name `dundore-homelab` as the tier-2 sibling and — unusually — state where tier-1 *fails* to meet
  its own contract (`D-29`: "dundore-homelab single-homes the L0/L5 machinery every site").
- `dundore-homelab/README.md` + `AGENTS.md` describe the relationship in both directions and defer
  program law up to `../ahab/AGENTS.md` and `../ahab/BLUEPRINT.md`. Verified consistent.

**Three defects in that picture:**

1. **`dundore-dnscontrol` is invisible.** It appears in **zero** entry points of the other two repos
   (`grep` for `dnscontrol` in ahab/README, START_HERE, AGENTS and homelab/README, AGENTS → no
   match; only `BLUEPRINT.md` D-register rows mention the *command*). Meanwhile BLUEPRINT's tier
   table puts "DNS zones" inside tier 2 — so a real, pushed, operating repo is unclassifiable from
   the docs, and its own README claims no relationship to the system.
2. **The tier table has 3 tiers but the estate has 6+ repos.** `ahab-inventory`, `ahab-config`,
   `ahab-modules` (the `bootstrap.sh` clone set) and `dundore-dnscontrol` have no tier row. Either
   state the mapping explicitly or state that these are submodules/aliases of tiers 1/2.
3. **The name itself is unsettled.** Every expansion in the repos reads
   **"Automated Host Administration & Build"** (`START_HERE.md`; `docs/FROZEN.md:13`;
   `archive/2026-09/REPOSITORY_RENAME.md:23`). The audit brief supplied "Advanced Host Automation
   and Build", which appears **nowhere** in the estate. Canonical: **Automated Host Administration &
   Build** — and it should be stated in `ahab/README.md` line 1, which currently never expands it.

---

## 6. Do-not-touch list

Correct, load-bearing, and **verified as-is** — editing these burns review time and risks the
contracts that hold the estate together. (`pass` on all four criteria; 126 files qualify in total —
the ones below are the ones someone is most likely to be tempted to "improve".)

| File | Why it must not change |
|---|---|
| `dundore-homelab/README.md` | The estate's reference Layer-0. 20/20 cited paths resolve, all 15 documented `make` targets exist, mutable facts are pointers only, and it publishes its own "Known not green — do not chase it, do not cite it as evidence" list. Copy this shape outward; do not edit it. |
| `dundore-homelab/AGENTS.md` | Carries only site-specific rules and defers program law to `../ahab/AGENTS.md`; `../ahab-config/queue/todo.txt` verified real. Explicitly refuses to restate law — that restraint is the design. |
| `dundore-homelab/docs/standards/doc-structure-2026-08-23.md` | The layering law this audit's §5 is built on. §6 also honestly records which of its own rules **no gate enforces** — the epistemic honesty the whole estate is trying to reach. |
| `dundore-homelab/docs/{ONBOARDING,BOOTSTRAP}.md`, `RUNBOOK-AUTHENTIK-ADMIN.md`, `RUNBOOK-AUTHENTIK-OUTPOST.md`, `RUNBOOK-ZAMMAD.md`, `OPEN-QUESTIONS.md`, `PROMOTIONS.md`, `mcp-channels.md` | Verified against the Makefile and tree; the prior audit's two P0s are demonstrably fixed here (`ONBOARDING.md:79` `make gate-venv`, `:84` `uptime-kuma-api==1.2.1`). |
| `dundore-homelab/docs/standards/gitops-2026-09-10.md` | Branch/GitOps canon, compiled to `bin/law-gate.sh`; the stale `local.yml` converge path it once carried is gone. |
| `dundore-homelab/CONTEXT.md` | 60 lines — exactly at its §4 budget, §6 ≤5 bullets, longest line 1,486 < 2,000, and gate-enforced. |
| `dundore-homelab/idp/*.md` (5 files) | Thin **on purpose**: "Those few lines are your whole context." The counter-example to "too thin to justify existing" — thinness here is context economy, correctly executed. |
| `dundore-homelab/.opencode/skills/*/SKILL.md` (9 files) | Operational agent skills over a live script surface. |
| `dundore-homelab/tests/fixtures/**` (7 files) | Deliberate test inputs for `rot-scan` / license-map. They are supposed to contain bad paths and bad licenses. Not documentation; never "fix" them. |
| `ahab/README.md` | Every line-numbered claim verified exactly (see §3.14), including the safety warning that bare `make` silently runs `git add -A` + `commit` + `tag`, re-confirmed by dry-run. Its §D **accuracy** is untouchable; only its **length** is in scope (§5.1). |
| `ahab/docs/{GLOSSARY,PLATFORM,PEDAGOGY,UI-UX,SHARED_LIBRARIES_GUIDE,FUTURE_FEATURES}.md` | Current (2026-09/10), routed, no dead links, no phantom references. |
| `ahab/docs/learn/{README,module-0-bootstrap}.md` | The guided ladder README points at; correct module-0-first shape. |
| `ahab/docs/developer/DEVELOPMENT_RULES.md` and `DEVELOPMENT_RULES_ANSIBLE_CONTROL.md` | The only two honest pointer stubs, and the embedded `sha256 b76115e5…bdc789` **matches the canonical file byte-for-byte**. This is the pattern D1/D3 should copy. |
| `ahab/playbooks/README.md` | Current (2026-09-20), 9 playbooks, no dead references — notable because its neighbours in `roles/` and `scripts/` are 2025-12. |
| `ahab/SPEC.md` | Layer-1 design authority, current 2026-10-09, license decision B-011 recorded consistently with `LICENSE` (verbatim Apache-2.0). |
| `ahab/docs/NETWORK_SWITCHES.md` | Actively corrected against reality — it states outright that **no** `ui` target exists and `make ui` exits 2, and names the stale claim it replaced. Model behaviour for a live doc. |
| `ahab/docs/state/PROBED-2026-09.md` + `ahab/evidence/*.md` | Append-only probe records, explicitly labelled non-authoritative by README. Freezing them is correct; do not "update" them. |
| `dundore-homelab/docs/archive/2026-09-22-context-6-full-note.md` | The single file `AGENTS.md` cites to prove a pointer was removed rather than silently yanked. Its existence is the evidence. |
| `ahab/docs/archive/**` (56 files) | Already retired, honestly labelled, and README routes to them only as provenance. Leave them; only the 0-byte files inside get deleted (D7) and the byte-identical `ABOUT_ANSIBLE_CONTROL.md` goes (D8). |

---

## 7. Limits of this audit — what was NOT verified

Stated so no downstream reader over-trusts a `pass`.

1. **Prose quality was not close-read for most files.** All 301 got four mechanical sweeps plus a
   purpose-line extraction; roughly 45 files were read closely (all entry points, the ahab.conf
   cluster, module docs, the map, both `todo.md`/`REFERENCE.md`, `dnscontrol/README.md`, the idp
   cards, and each duplicate cluster). A `pass` in column **B** means "no evidence of a reader-task
   defect in what was read", not "designed well". Column **D** is the better-supported of the two —
   it rests on size, budget, and routing measurements.
2. **No live services were probed.** The brief's criterion A asks about inventory names and
   commands; this audit verified docs against **the repo tree, Makefiles, scripts, and git history
   only**. Claims about running systems — `uptime.dundore.net` monitors, NetBox rows, `/nas/secrets`
   contents, the 2026-11-30 `findmnt /nas` measurement in the homelab README, AWX/Gitea state —
   were **not** re-probed. Per the estate's own probe law those are authority for live state; where a
   doc says "measured 2026-11-30", this audit records that as dated-but-unreproducible-here.
3. **No gate was run to completion.** `make -n` (dry-run) established the ahab default-goal claim.
   `make gate`, `law-gate.sh`, and `rot-scan.sh` were **read**, not executed — so "this breach does
   not fail a gate" (§3.8) is a reading of `bin/law-gate.sh:89-94`, not an observed green run. The
   prior audit's live-URL probe results were taken as its own evidence, not re-run.
4. **Vendored trees excluded, with one exception reported.** `.ansible/` (173 `.md`) and `.venv/`
   (65 `.md`) were excluded as gitignored upstream content per §0.2; the one finding from inside
   them (D10, the 157-file ahab shadow copy) is reported because it is a hazard to agents working in
   this repo, not because upstream docs were audited.
5. **Dead-link resolution has known edges.** A link was counted dead only if it failed to resolve
   against the containing directory, the repo root, the estate root, and all three repos. Placeholder
   syntax (`path/to/file.md`, `<angle>` tokens, `…`) was filtered. Residual false positives are
   possible in files that cite paths in *other* estate repos not present in this checkout — §3.11
   separates that class explicitly rather than silently counting it.
6. **Verdicts are recommendations, and none were applied.** No file was created (other than this
   report), edited, moved, or deleted. `DELETE` on the 14 files and `ARCHIVE` on the 102 are
   proposals for a human to approve — several `ARCHIVE` rows are 2025-12 records that may still be
   cited by commits or tickets outside these three repos.
7. **`ahab.conf`: absence, not intent.** Verified never tracked on any branch and absent from both
   `ahab/` and its parent directory. Whether it is meant to be created (and the code is right) or
   abandoned (and the code and rules are wrong) is an operator decision; this audit reports the
   contradiction and the silent-default hazard, not a ruling.

---

*Report generated 2026-12-01 on `d701.dundore.net` against `/home/wdundore/git/{ahab,dundore-homelab,dundore-dnscontrol}`.
301 Markdown files, 61,231 lines, 2,919,315 bytes. No documentation file was modified.*
