# Ahab — tier-1 machinery

Ahab is the **control repo** of a homelab program: tier 1 of a 3-tier split, holding the
environment-agnostic infrastructure code once — bootstrap and core infra roles, the module
system, gate scripts, Makefile/CI templates. **Zero org-specific values live here**: site
repos (tier 2, e.g. `dundore-homelab`) carry inventory and site-specific roles, application
repos (tier 3) carry only code. The placement test is owned by
[BLUEPRINT.md § Portability Contract](BLUEPRINT.md).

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

```bash
make help                  # the target list, generated from the ## comment on each target line
make check-prerequisites   # the tools this Makefile shells out to
```

`make help` derives the list from the [Makefile](Makefile) plus what it includes
([docs/development/Makefile.safety](docs/development/Makefile.safety)); a target without a `##`
comment stays unadvertised, which is how internal helpers stay internal. Unknown targets **fail
loudly** — the catch-all rule at the end of the Makefile exits 2, so a typo can never fake success
(the earlier silent catch-all was a cheat vector, **D-39**). Whether these commands currently
*work* is a BLUEPRINT fact, not a README claim: see its M0 milestone row and the vagrant-gate
defect **D-25 / B-017**.

The list is *derived*, but not written in only one place: [ABOUT.md](ABOUT.md),
[DEVELOPMENT_RULES.md](DEVELOPMENT_RULES.md), [LESSONS_LEARNED.md](LESSONS_LEARNED.md) and
[docs/NETWORK_SWITCHES.md](docs/NETWORK_SWITCHES.md) restate parts of it by hand, and some of what
they name — `make verify-install` among them — is not a target here. That restatement drift is
**D-45 / D-18** debt; `make help` is the only source.

## Layout

| Area | Owns |
|---|---|
| `roles/` `config-roles/` `playbooks/` | Ansible desired state — the single home of every setting (doc layer 3) |
| `modules/` + [MODULE_REGISTRY.yml](MODULE_REGISTRY.yml) | the module system: the registry lists each module as a directory here with `status: planned` until its `module.yml` exists. Derive, don't copy — `grep -n version MODULE_REGISTRY.yml` for the registry version, `ls modules/` for what is on disk today (**D-17**) |
| `inventory/` `group_vars/` `config/` | inventory, variables, config templates; the nested `Makefile*` variants in these trees are **D-18** |
| `lib/` `scripts/` `tests/` | shared shell, the audit/gate scripts the Makefile calls, and the local suites |
| `audit/` | the Python audit tooling and its own pytest suite |
| `evidence/` | proof — test output, probe logs, dated hygiene records (doc layer 4; plans live elsewhere) |
| `docs/` | deeper reference. **Deeper** below names the common entry points, not the whole tree — anything it does not name is routed by [docs/DOCUMENTATION_MAP.md](docs/DOCUMENTATION_MAP.md) |
| `.github/` | the contribution surface: issue forms, PR template, contributing + security policy, CI workflow |

## Verify a change

The gate is what CI runs: [`.github/workflows/test.yml`](.github/workflows/test.yml) — that workflow
being green is done. [TESTING.md](TESTING.md) is the how, [evidence/](evidence/) is where proof
lands. Read the local target list from `make help`; this page does not copy it, because a copy rots
the moment the code moves (**D-45** precedent).

## Invariants

- **Promotion is one direction**: `dev → prod`, never the reverse — a reverse merge once cost real
  documentation work; [BRANCHING_STRATEGY.md](BRANCHING_STRATEGY.md) carries the incident and its count.
- **Every inconsistency takes the register path**: register → fix in code → converge → spark-audit →
  close; manual fixes are the drift (**BLUEPRINT.md § Convergence Law**). Look an id up instead of
  memorizing one: `grep -n 'D-55' BLUEPRINT.md`.
- **Nested `Makefile*` variants and dangling includes remain** — derive them, don't copy a number:
  `find . -maxdepth 3 -name 'Makefile*' -not -path './.git/*'` (**D-18**). Top-level doc vintage is
  likewise derived: `ls *.md | wc -l`.
- **`docs/archive/` is the retired set** — read-only history that teaches the old doc set; cite it as
  provenance, and go to the live doc for truth.

## Deeper

| Branch — you need… | Read |
|---|---|
| development rules | [DEVELOPMENT_RULES.md](DEVELOPMENT_RULES.md) |
| module system internals | [docs/MODULE_ARCHITECTURE.md](docs/MODULE_ARCHITECTURE.md) |
| design rules for any UI or fleet surface | [docs/UI-UX.md](docs/UI-UX.md) |
| network switches | [docs/NETWORK_SWITCHES.md](docs/NETWORK_SWITCHES.md) |
| security model, or how to report a vulnerability | [docs/SECURITY_MODEL.md](docs/SECURITY_MODEL.md), [.github/SECURITY.md](.github/SECURITY.md) |
| to contribute, file an issue, or meet the PR bar | [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md), [.github/ISSUE_TEMPLATE/](.github/ISSUE_TEMPLATE/), [.github/PULL_REQUEST_TEMPLATE.md](.github/PULL_REQUEST_TEMPLATE.md) |
| document/code standards, teaching design | [docs/STANDARDS.md](docs/STANDARDS.md), [docs/PEDAGOGY.md](docs/PEDAGOGY.md) |
| educational-standards mapping (archived 2026-09: teaches the retired doc set) | [standards-registry.yml](standards-registry.yml), [feature-standards-map.yml](feature-standards-map.yml), [docs/archive/2026-09/GEORGIA_STANDARDS_VERIFICATION.md](docs/archive/2026-09/GEORGIA_STANDARDS_VERIFICATION.md) |
| audit plan, reports, tooling | [AUDIT_PLAN.md](AUDIT_PLAN.md), [docs/audits/](docs/audits/), [audit/README.md](audit/README.md) |
| debt and release history | [TECHNICAL_DEBT.md](TECHNICAL_DEBT.md), [CHANGELOG.md](CHANGELOG.md) |
| past probes and live state | [docs/state/](docs/state/) (append-only, not authoritative), [evidence/](evidence/) |
| the why of this entrypoint: the 2026-09-11 cold audit and the README it removed, claims unre-verified | [docs/FROZEN.md](docs/FROZEN.md) |
| license terms: Apache-2.0, commercial use, patent grant (relicense closed **B-011** — the B-register carries the date) | [LICENSE](LICENSE) |
