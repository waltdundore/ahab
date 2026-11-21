<!-- STATUS: active · LAST AUDIT: 2026-10-28 (README vs. tree: command surface, safety claims, doc pointers) · EXPIRES: 2027-01-15 -->

# Ahab — program authority, tier-1 intent

Ahab is the **control repo** of a homelab program: tier 1 of a 3-tier split — the program authority
([BLUEPRINT.md](BLUEPRINT.md)), the module system's intent, gate scripts, Makefile/CI templates. The
placement test is [BLUEPRINT.md § Portability Contract](BLUEPRINT.md); site repos (tier 2, e.g.
`dundore-homelab`) carry inventory and site-specific roles, application repos (tier 3) carry only code.

**Tier 1 holds the machinery as intent, not as a working tree.** **D-29** (`grep -n 'D-29' BLUEPRINT.md`)
records the inversion: ahab `roles/` is LAMP-era leftovers, `modules/` and `config-roles/` are uninitialized
submodules, and — operative clause — "dundore-homelab single-homes the L0/L5 machinery every site"; the sibling README says
the same. Today the machinery runs in `../dundore-homelab`; this repo holds the authority, the laws, and
the templates, and the portability contract is the law this repo must converge to — not a description of
it. Do not trust a portability claim here over the register row.

**The zero-org-values law is already breached here** — law and breaches, both stated; the breaches are `inventory/dev/raspberry-pi.yml:12` (`ansible_user: wdundore`), `roles/apache/tasks/main.yml:60` (fetches `raw.githubusercontent.com/waltdundore/waltdundore.github.io`), and `playbooks/deploy-workstation.yml:15` (`waltdundore/ahab.git`). They take the register path (§Invariants).

## Start here

| Branch — you are… | Read (what that doc is) |
|---|---|
| new, want the guided front door | [START_HERE.md](START_HERE.md) — **Choose your door**: curious · new operator · contributor · site owner · agent/model; the agent door hands off to that file's **For models and agents** ladder |
| learning by doing, empty box → provable rebuild | [docs/learn/README.md](docs/learn/README.md) — the ladder, Module 0 first |
| here for the payoff: what you actually get | [docs/PLATFORM.md](docs/PLATFORM.md) |
| blocked on an unfamiliar word | [docs/GLOSSARY.md](docs/GLOSSARY.md) |
| an agent needing live context | [AGENTS.md](AGENTS.md); channel wiring lives in the sibling checkout: [../dundore-homelab/docs/mcp-channels.md](../dundore-homelab/docs/mcp-channels.md) |
| asking what is true, what is next, what is blocked | [BLUEPRINT.md](BLUEPRINT.md) — layer-1 program authority: mission, process laws, milestone ledger, live-probed facts, blockers (`B-###`), drift register (`D-##`). Not written there with evidence → not true |
| asking which doc owns a fact | [docs/DOCUMENTATION_MAP.md](docs/DOCUMENTATION_MAP.md) — the doc-altitude index (2025-12 vintage: some rows still name archived paths, and that drift is its own D-register debt); [BLUEPRINT.md § Documentation Hierarchy](BLUEPRINT.md) is the layer-authority table above it |
| designing this repo's layer | [SPEC.md](SPEC.md) |
| asking what is up **right now** | the site's public Uptime-Kuma status page — live monitors, not prose (law 12) |

## Run it

**Plain `make` here does not print help — the default goal is `checkpoint`.** There is no
`.DEFAULT_GOAL`; the `-include` of [docs/development/Makefile.safety](docs/development/Makefile.safety)
(Makefile:11) puts the safety file's first target first, so bare `make` resolves to **`checkpoint`**
(Makefile:29-31; confirmed by dry-run). Bare `make` errors for want of `MSG` and commits nothing —
but `make checkpoint MSG=…` runs `git add -A` + `git commit` + `git tag` (Makefile.safety:26-28),
silently commits the **whole tree**. Never run either to "see what happens"; name the target.

```bash
make help                  # the target list — NAME it; a bare make is checkpoint (above)
make check-prerequisites   # the tools this Makefile shells out to (read-only)
make test                  # local test legs — a subset of CI (§Verify a change); it dirties .test-status
```

`make help` derives the list from the [Makefile](Makefile) plus what it includes
([docs/development/Makefile.safety](docs/development/Makefile.safety)); a target without a `##` comment
stays unadvertised, which is how internal helpers stay internal. Unknown targets **fail loudly** — the
catch-all rule at the end of the Makefile exits 2, so a typo can never fake success (the earlier silent
catch-all was a cheat vector, **D-39**). Whether these commands currently *work* is a BLUEPRINT fact, not
a README claim: see its M0 milestone row and the vagrant-gate defect **D-25 / B-017**.

The list is *derived*, but not written in only one place: [ABOUT.md](ABOUT.md),
[DEVELOPMENT_RULES.md](DEVELOPMENT_RULES.md), [LESSONS_LEARNED.md](LESSONS_LEARNED.md) and
[docs/NETWORK_SWITCHES.md](docs/NETWORK_SWITCHES.md) restate parts of it by hand, and some of what they
name — `make verify-install` among them — is not a target here. That drift is **D-45 / D-18** debt;
`make help` is the only source.

**The empty-box chain**, each step **mutating** (§Safe vs mutating): `make install-prerequisites` (installs Vagrant/VirtualBox/Ansible/Docker on this machine) → `make bootstrap` (clones and symlinks the four-repo estate — `ahab`, `ahab-inventory`, `ahab-config`, `ahab-modules`; a solo checkout of this repo is not that structure) → `make install` (runs `vagrant up`: creates a VM).

## Safe vs mutating

- **Mutates the machine:** `install-prerequisites` (installs packages, asks become-pass), `bootstrap` (clones the four repos, writes symlinks), `install` (`vagrant up` — creates a VM), `network-switches` (tasks against the dev inventory), `setup-secrets` (wires the private secrets repo).
- **Mutates git:** `checkpoint MSG=…` — commits the whole tree, and it is the default goal (§Run it); `rollback-last` — an **unguarded `git reset --hard`** (§Recover); `clean` — destroys the workstation VM and removes `.vagrant`.
- **Read-only by name:** `help`, `check-prerequisites`, `status`, `milestone-status`, `show-checkpoints`, `safety-check`, `check-secrets-access`. `test` and `audit` read the tree and run suites; they may need the prerequisite tools (§Prerequisites).
- **Dirties the tree on success:** a green `make test` writes the tracked file `.test-status` (scripts/record-test-pass.sh:11) — that modified file is the run's own fingerprint, not a stray change, and the default `checkpoint` (§Run it) will `git add -A` it into the next commit.

## Prerequisites that break later

Passes `make help` on a fresh box, then fails at the first real run:

- **`../waltdundore.github.io` is an undeclared fourth checkout**: the root symlink `public_www_content → ../waltdundore.github.io/` is **dangling** here (`ls ../waltdundore.github.io` → no such directory), and `roles/apache/tasks/main.yml:60` fetches the same repo by URL — a front-door path silently depends on a repo `bootstrap` never clones.
- **`modules/` is an uninitialized submodule** (`.gitmodules` → `ahab-modules`): `ls modules/` is empty until `git submodule update --init` — and even initialized, the registry is intent (§Layout).
- **CI runs on a clean runner; you do not**: [test.yml](.github/workflows/test.yml) is `ubuntu-latest`, while local `make test` needs Vagrant/VirtualBox/Docker — `make check-prerequisites` names what is missing.
- **The private secrets repo** must be reachable for `setup-secrets` / `check-secrets-access`; its layout and access are [docs/SECRETS_ARCHITECTURE.md](docs/SECRETS_ARCHITECTURE.md) — this page does not name the repo's location.

## Layout

| Area | Owns |
|---|---|
| `roles/` `config-roles/` `playbooks/` | Ansible desired state — the single home of every setting (doc layer 3); `roles/` is LAMP-era leftovers and `config-roles/` an **uninitialized submodule** (`ls config-roles/` is empty), both per **D-29** (§intro) |
| `modules/` + [MODULE_REGISTRY.yml](MODULE_REGISTRY.yml) | the module system is **intent only**: `ls modules/` is empty (the other uninitialized submodule, §intro) and every entry in the registry is `status: planned` ("catalog intent", MODULE_REGISTRY.yml:38) — `make install MODULES=<x>` cannot yet do what it sounds like. Derive, don't copy — a count inlined here is what drifted (**D-45** precedent): `grep -c 'path: "modules/' MODULE_REGISTRY.yml` for entries, `grep -n version MODULE_REGISTRY.yml`, `ls modules/` (**D-17**) |
| `inventory/` `group_vars` `config/` | inventory, variables, config templates; the nested `Makefile*` variants in these trees are **D-18** |
| `lib/` `scripts/` `tests/` | shared shell, the audit/gate scripts the Makefile calls, and the local suites |
| `audit/` | the Python audit tooling and its own pytest suite |
| `evidence/` | proof — test output, probe logs, dated hygiene records (doc layer 4; plans live elsewhere) |
| `docs/` | deeper reference. **Deeper** below names the common entry points, not the whole tree; [docs/DOCUMENTATION_MAP.md](docs/DOCUMENTATION_MAP.md) indexes doc altitude but is 2025-12 vintage (§Start here) — confirm any path it names still exists before following it |
| `.github/` | the contribution surface: issue forms, PR template, contributing + security policy, CI workflow |

## Verify a change

**Done is observable locally, not only in the workflow.** `make test` (Makefile:147) runs the legs the CI
suite runs (nasa · security-standards · integration · refs); `make audit` runs the accountability audit over
the code. [`.github/workflows/test.yml`](.github/workflows/test.yml) fires on push/PR to `prod`/`dev` and
**also** runs a bare repo-wide `ansible-lint` (:39) and an `ansible-playbook --syntax-check` pass
(test.yml:34); locally `make test` runs `ansible-lint` only scoped to `playbooks/*.yml` (via
`test-security-standards`), and no local leg runs `--syntax-check` — so green here is a subset of the workflow,
not parity with it. [TESTING.md](TESTING.md) is the how,
[evidence/](evidence/) is where proof lands. This page names only the **safety-critical** targets (§Safe vs
mutating, §Recover); the full list stays derived — `make help` is the source, a copy rots (**D-45**).

**The pipeline is unfinished by design — read the red correctly.** `make milestone-1` is the only built step
of the eight-step pipeline; `milestone-2`…`milestone-8` exit non-zero via a shared helper, "not built yet"
(Makefile:272-274, 299) — that failure means *the gate does not exist yet*, not *your change broke the
gate*. `make milestone-status` shows where the pipeline stands.

## Invariants

- **Promotion is one direction**: `dev → prod`, never the reverse — a reverse merge once cost real
  documentation work; [BRANCHING_STRATEGY.md](BRANCHING_STRATEGY.md) carries the incident and its count.
- **Every inconsistency takes the register path**: register → fix in code → converge → spark-audit → close; manual fixes are the drift (**BLUEPRINT.md § Convergence Law**). Look an id up instead of memorizing one: `grep -n 'D-55' BLUEPRINT.md`.
- **Nested `Makefile*` variants and dangling includes remain** — derive them, don't copy a number: `find . -maxdepth 3 -name 'Makefile*' -not -path './.git/*'` (**D-18**). Top-level doc vintage is likewise derived: `ls *.md | wc -l`.
- **[docs/archive/](docs/archive/)** and **[docs/archive/module-system/](docs/archive/module-system/)** are the retired
  set — read-only history that teaches the old doc set; cite it as provenance, and go to the live doc for truth.
  Individual archived files are deliberately not indexed one by one; browse the directory.

## Recover

- **Before destructive work:** `make safety-check` fails while the tree has uncommitted changes; `make checkpoint MSG="why"` saves state deliberately — knowing it stages the whole tree (§Run it).
- **Undo a checkpoint:** `make rollback-last` is an **unguarded `git reset --hard`** to the most recent `checkpoint-*` tag (Makefile.safety:33-42) — uncommitted work is destroyed with no prompt. Look first with `make show-checkpoints`.
- **VM state:** `make clean` destroys the workstation VM and removes `.vagrant` — VM loss only; git history is untouched.

## Deeper

| Branch — you need… | Read |
|---|---|
| development rules | [DEVELOPMENT_RULES.md](DEVELOPMENT_RULES.md) |
| to set up a machine, go to production, or ship a release | [docs/PREREQUISITES.md](docs/PREREQUISITES.md), [docs/PRODUCTION_SETUP.md](docs/PRODUCTION_SETUP.md), [docs/PRODUCTION_DEPLOYMENT.md](docs/PRODUCTION_DEPLOYMENT.md), [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md) |
| the secrets repo: layout, access, why it is private | [docs/SECRETS_ARCHITECTURE.md](docs/SECRETS_ARCHITECTURE.md) |
| module system internals | [docs/MODULE_ARCHITECTURE.md](docs/MODULE_ARCHITECTURE.md) |
| design rules for any UI or fleet surface | [docs/UI-UX.md](docs/UI-UX.md) |
| network switches | [docs/NETWORK_SWITCHES.md](docs/NETWORK_SWITCHES.md) |
| security model, or how to report a vulnerability | [docs/SECURITY_MODEL.md](docs/SECURITY_MODEL.md), [.github/SECURITY.md](.github/SECURITY.md) |
| to contribute, file an issue, or meet the PR bar | [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md), [.github/ISSUE_TEMPLATE/](.github/ISSUE_TEMPLATE/), [.github/PULL_REQUEST_TEMPLATE.md](.github/PULL_REQUEST_TEMPLATE.md) |
| document/code standards, teaching design | [docs/STANDARDS.md](docs/STANDARDS.md), [docs/PEDAGOGY.md](docs/PEDAGOGY.md) |
| educational-standards mapping (archived 2026-09: teaches the retired doc set) | [standards-registry.yml](standards-registry.yml), [feature-standards-map.yml](feature-standards-map.yml), [docs/archive/2026-09/GEORGIA_STANDARDS_VERIFICATION.md](docs/archive/2026-09/GEORGIA_STANDARDS_VERIFICATION.md) |
| audit plan, reports, tooling | [AUDIT_PLAN.md](AUDIT_PLAN.md), [docs/audits/](docs/audits/), [audit/README.md](audit/README.md) |
| debt and release history | [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md), [CHANGELOG.md](CHANGELOG.md) |
| unscheduled ideas and where each would plug in | [docs/FUTURE_FEATURES.md](docs/FUTURE_FEATURES.md) |
| how a past session got here (2025-12 records, read-only) | [docs/DOCUMENTATION_MAP.md](docs/DOCUMENTATION_MAP.md#history-and-dated-records) |
| past probes and live state | [docs/state/](docs/state/) (append-only, not authoritative), [evidence/](evidence/) |
| the why of this entrypoint: the 2026-09-11 cold audit and the README it removed, claims unre-verified | [docs/FROZEN.md](docs/FROZEN.md) |
| license terms: Apache-2.0, commercial use, patent grant (relicense closed **B-011** — the B-register carries the date) | [LICENSE](LICENSE) |
