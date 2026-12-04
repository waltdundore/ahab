<!-- STATUS: history (dated audit record) · OWNER: PM (ahab program) · WRITTEN: 2026-12-03 · EXPIRES: 2027-03-03
Report only. No documentation file was edited to produce it. -->

# Prerequisites and documentation verification — 2026-12-03

Off-estate pass from the operator's Mac (`/Users/waltdundore/git`) before any further
structural work on ahab / dundore-homelab / geekend. **Live services were not re-measured**
(per `dundore-homelab/NEED_HELP.md` §10); live facts below are quoted from that file's
2026-12-02 measurements on d701, and every repo fact carries the command that reproduces it.

Scope: tool prerequisites on this box; `ahab/BLUEPRINT.md`; every tracked `.md` in ahab,
dundore-homelab and geekend (320 files). wcss_fedora is out of scope (read-only, by operator
instruction).

## 1. Prerequisites on this box

| # | Finding | Reproduce | Severity |
|---|---|---|---|
| P1 | **The pinned toolchain cannot run on this Mac's default Python.** `ansible-core==2.21.4` (homelab `Makefile` pin) supports Python ≤ 3.14; `python3` here is 3.15.2, where 2.21.4 crashes at import (`module 'dataclasses' has no attribute '_is_type'`). `make gate-venv` runs plain `python3 -m venv`, so the documented repair builds an unusable venv. A venv built with `/opt/homebrew/bin/python3.14` passes `make gate-preflight`. | `python3 --version`; `make gate-venv` then `.venv/bin/ansible --version` | blocks every local gate — **fixed on branch** homelab `chore/raise-ansible-core-2.22` (`d3be760`): pin raised to ansible-core 2.22.1 / ansible-lint 26.11.1 (controller Python ≥ 3.13); `make gate-venv` on 3.15 → preflight OK; syntax + lint unchanged (0/0 on 143 files) |
| P2 | homelab `.venv` has drifted to ansible-core 2.22.0 / ansible-lint 26.11.0 (pins 2.21.4 / 26.9.0) — probably a by-product of P1. Any "green" from that venv is not a gate result. | `make doctor` | gate results untrustworthy — resolved by P1's pin raise (re-run `make gate-venv`) |
| P3 | `scripts/doctor.sh` reports the fleet key mode as `?` and FAILs it on macOS: it uses GNU `stat -c '%a'` (lines 36, 54). The key is in fact `0600`. | `stat -f %Lp keys/service_id` | false FAIL |
| P4 | SSH identity name is not agreed: homelab `Makefile:74` defaults `SSH_IDENTITY` to `~/.ssh/ansible_user`; ahab `SPEC.md:35` and `BLUEPRINT.md:606` say `~/.ssh/id_ansible_user`. This box has only the latter, so doctor FAILs and converge targets would not find the key. | `ls ~/.ssh/*ansible_user*` | converge blocked on this box |
| P5 | ahab `make check-prerequisites` fails: Docker not installed on this Mac. The lab runs on VirtualBox (7.2.18) and Vagrant (2.4.9), both present. | `make check-prerequisites` | decide whether Docker is really required here |
| P6 | `/nas` is not mounted (NO-NAS profile); commit-time secret hook not installed (`make hooks`). | `make doctor` | expected off-estate; hook is a 1-line fix |
| P7 | homelab's own gate is red on untouched `origin/prod`: law-gate FAILs `inventory unreadable` and `todo.md is 411 lines (budget 400)`; rot-scan reports CI push triggers that never fire for `dev`/`prod`. The 2026-12-01 execution record reported law-gate `0 fail`; it regressed since. | `bash bin/law-gate.sh`, `bash bin/rot-scan.sh` on a clean `origin/prod` worktree | CI cannot catch a bad change |
| P8 | Estate repos named by docs are not on this box: `ahab-config` (holds the estate queue `queue/todo.txt` that ahab `AGENTS.md` names as work intake) and `ahab-secrets`. `ahab-modules` (ahab's `modules` submodule) has only a `production` branch — outside the two-trunk law. | `git ls-remote --heads https://github.com/waltdundore/ahab-modules.git` | onboarding gap; trunk-law breach |
| P9 | **Host divergence.** `DOCUMENTATION_AUDIT_2026-12-01-EXECUTION.md` records unpushed homelab work on d701 (runbooks, a 639-line `todo.md`, a newer doc-structure law) and asks for reconciliation before merging. Whether that happened is not visible from here. Every doc verdict in this report is about the pushed trees. | on d701: `git status`, `git log origin/prod..` | verdicts may not match d701 |
| P10 | Recent changes reach `prod` directly as commits titled `test` (ahab `677b969`, `9ddafdc`, `abf95b7`; homelab `1a816ec`, `0deadf6`, `3a2d5f2`, and `4abe48f` by `ahab-d701-builder`) — the PR-only GitOps law is not enforced (BLUEPRINT B-015). | `git log origin/prod --format='%h %an %s' -10` | no review gate |

## 2. BLUEPRINT validation

BLUEPRINT is the program authority ("not written there with evidence → not true"). Measured
against the tree and the 2026-12-02 live measurements:

| # | BLUEPRINT says | Reality | Evidence |
|---|---|---|---|
| BP1 | M3 "NetBox inventory SSoT — blocked by M2" | NetBox is deployed and serving on prod (d701). The milestone order no longer describes the work. | NEED_HELP.md §2.6, §9 |
| BP2 | M0 exit gate needs a Kuma alert on a kill-switch drill | Kuma has **0 notification channels**; nothing can alert. M0 cannot pass until one exists. | NEED_HELP.md §2.5 |
| BP3 | B-001 and B-014 treat AWX as live and as the unlock path | AWX retired 2026-12-02; controller is now **Jenkins + ansible CLI** (ruling R1, `docs/202061203.md`, 2026-12-03). Law 6, M6, SPEC §5.5/§6/P7 still name the d701 orchestrator — superseded the day after it was written (row A0 there). | `grep -n 'AWX\|orchestrator\|ansible-runner' BLUEPRINT.md SPEC.md` |
| BP4 | Portability table (`:324`) lists docker, traefik, nfs, netbox, uptime-kuma, openbao, authentik as tier-1 ahab roles | ahab `roles/` = apache, chrony, mysql, php. Those roles live in dundore-homelab. Intent written as fact (row A5). | `ls roles/` |
| BP5 | D-12 "traefik broken end-to-end"; D-22 "uptime → dev"; D-36 dev Traefik serves uptime; D-50/D-55 NetBox staged on dev; ":496 13 dev-kuma monitors" vs ":549 12 monitors" | All false as of 2026-12-02 (valid TLS on prod; uptime → prod; NetBox on prod only; 36 monitors). Unfixed since NEED_HELP §9 listed them — the only ahab commits since are titled `test`. | NEED_HELP.md §9; `git log 677b969..origin/prod -- BLUEPRINT.md` |
| BP6 | M7 exit gate: "every cited command resolves to a real make rule" | Not met — see §3 (9 distinct nonexistent targets cited as instructions in live ahab docs, incl. the binding `DEVELOPMENT_RULES.md`). | §3 |
| BP7 | M1 exit gate: "plug-in socket IMPLEMENTED — zero implementations estate-wide" | Still zero on any trunk. A first implementation exists on unpushed local branches: ahab `feat/ahab-collection` (`4082c28`) + homelab `feat/consume-ahab-collection` (`47f1ebb`) — row B5 of `docs/202061203.md`. | `ls modules/`; homelab has no ahab consumer |
| BP8 | Status language implies production ("prod kuma", promotion to production) | Ruling R3 (2026-12-03): the estate is **alpha/test**, never finished. BLUEPRINT should state that once (row A6). | `docs/202061203.md` R3 |

**Consequence for planning.** M1 (the plug-in socket) is the true critical path: M2–M6 all
inherit from it, and it is the one milestone that needs no live access to advance.

## 3. Mechanical scan — all 320 tracked `.md` files

Checker: links, anchors, backticked repo paths, `make <target>` against every Makefile in the
repo. History files (archive/, audits/, evidence/, history/, state/, dated names) are reported
separately — they are append-only by law, so dead references there are expected.

| Repo | Live files | Dead links | Dead anchors | Unresolved paths | Nonexistent make targets |
|---|---|---|---|---|---|
| ahab | 60 | 0 | 1 | 128 | 87 (most are homelab targets cited without saying so) |
| dundore-homelab | 44 | 0 | 0 | 35 | 1 (a test fixture, deliberate) |
| geekend | 24 | 0 | 0 | 15 | 2 (homelab/ahab targets in todo.md) |

Dead links are 0 in live docs — the 2026-12-01 pass held. The remaining defects are
**instructions a reader would run and get an error**:

- `make release-check` — `BRANCHING_STRATEGY.md:133`, `docs/RELEASE_CHECKLIST.md:37,42,85`
- `DEVELOPMENT_RULES.md` (the binding rules): `:27 make audit-priorities` (also claims it "runs automatically before every build"), `:201 make audit-docs`, `:429 make deploy-apache`
- `docs/PRODUCTION_SETUP.md:871,899,901` — `make setup-production`, `make test-production`
- `config/README.md:333 make validate-production-config`; `docs/STANDARDS.md:630 make validate-nasa`
- `docs/learn/module-0-bootstrap.md` — the first lesson of the learning ladder teaches `make lab-up`/`lab-verify`/`lab-host`/…, which exist only in dundore-homelab and are BLOCKED there (D-25).
- BLUEPRINT cites homelab paths without the repo (`roles/lab_host`, `inventory/fleet.yml`, `roles/netbox`, `playbooks/provision.yml`); from an ahab checkout they do not resolve.
- homelab docs cite `state/status.json` / `state/events.jsonl`: gitignored runtime files that exist only on the control node — correct there, unresolvable in a clone; should say so where cited.
- geekend: `apps/server`, `apps/web` (SPEC, BUILD-GUIDE, layout) are the planned v1 layout and do not exist yet — fine if worded as plan.

## 4. Semantic pass — live docs vs verified facts

(filled from the worker run; see §7 for method)

## 5. Known and still open (do not re-audit; execute)

- `dundore-homelab/NEED_HELP.md` round-2 **APPROVED FOR EXECUTION** (R1–R5): not executed on any trunk visible here.
- `ahab/docs/202061203.md` rows A0–A6 (doc contradictions) and B1–B11 (pre-approved refactors, R4).
- `dundore-homelab/idp/inputs/operator-review-2026-12-03.md` S1/S2, D1–D3, P1–P5, U1–U6 (untracked on this box — not yet committed).

## 6. Contradictions between operator documents of the same day

- `operator-review-2026-12-03.md` §2 S1 (08:18) says re-base queue row A1 to "the d701
  orchestrator + ansible-runner". `docs/202061203.md` R1 (08:37) says the controller is
  **Jenkins + ansible CLI** and supersedes that wording. R1 is later and explicit; S1 should be
  re-worded before a worker is briefed from it.

## 7. Method and limits

- Mechanical scan: a deterministic script over `git ls-files '*.md'`.
- Semantic pass: each live doc, line-numbered, sent with a 19-item facts sheet to the LAN Qwen
  nodes (gx10-6ca0, gx10-741d); any finding whose quote is not literally on the cited line is
  dropped automatically; every finding reported in §4 was then re-read by hand.
- NOT VERIFIED: live services (no re-measure, by design); d701's unpushed tree (P9);
  `ahab-config` beyond its queue file; wcss_fedora (out of scope); history files beyond the
  mechanical scan.
