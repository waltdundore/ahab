<!-- STATUS: active · REBUILT: 2026-12-01 (replaced the 2025-12 map that still ordered readers to use the removed ahab.conf) · EXPIRES: 2027-03-01 -->

# Documentation map — which file owns which fact

One row per fact-type, one owner per fact. Everywhere else **points** here; a second copy of a
fact is drift (D-45). [BLUEPRINT.md § Documentation Hierarchy](../BLUEPRINT.md) is the
layer-authority table above this one. `docs/archive/` is the retired set: provenance, never truth.

## Fact → owner

| Fact | Owner | Notes |
|---|---|---|
| Mission, process laws, milestones, blockers (B-###), drift register (D-##) | [BLUEPRINT.md](../BLUEPRINT.md) | layer-1 authority; not written there with evidence → not true |
| This repo's design | [SPEC.md](../SPEC.md) | layer 1 |
| Binding contribution rules | [DEVELOPMENT_RULES.md](../DEVELOPMENT_RULES.md) | root copy canonical; `docs/developer/` holds pointer stubs — the link is the contract (sha-pin convention retired 2026-12-11; the pins had rotted) |
| Branch model, promotion direction | [BRANCHING_STRATEGY.md](../BRANCHING_STRATEGY.md) | root copy canonical |
| Agent entry contract | [AGENTS.md](../AGENTS.md) | machine door; humans use [README.md](../README.md) |
| Human front doors | [README.md](../README.md) · [START_HERE.md](../START_HERE.md) | routers only — facts live in the owners in this table |
| **Configuration (OS versions, VM settings, packages)** | `inventory/group_vars/` + role defaults | `ahab.conf` was REMOVED 2026-09-28 — it never existed on disk; any doc ordering you to read or source it is stale |
| Module intent | [MODULE_REGISTRY.yml](../MODULE_REGISTRY.yml) | every entry `status: planned`; `modules/` is an uninitialized submodule. Prose module docs retired to [archive/module-system/](archive/module-system/) |
| Make targets | `make help` (derived) | never a copied list in prose |
| How to test, read CI red, promote | [TESTING.md](../TESTING.md) | |
| Machine prerequisites + fresh-box gotchas | [PREREQUISITES.md](PREREQUISITES.md) | |
| Production setup / deployment / release | [PRODUCTION_SETUP.md](PRODUCTION_SETUP.md) · [PRODUCTION_DEPLOYMENT.md](PRODUCTION_DEPLOYMENT.md) · [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) | |
| Secrets repo layout and access | [SECRETS_ARCHITECTURE.md](SECRETS_ARCHITECTURE.md) | values never in git — references only |
| Security model · reporting | [SECURITY_MODEL.md](SECURITY_MODEL.md) · [.github/SECURITY.md](../.github/SECURITY.md) | |
| STIG compliance | [ANSIBLE_STIG_COMPLIANCE.md](ANSIBLE_STIG_COMPLIANCE.md) · [DOCKER_STIG_COMPLIANCE.md](DOCKER_STIG_COMPLIANCE.md) | |
| Network switches | [NETWORK_SWITCHES.md](NETWORK_SWITCHES.md) | actively corrected against reality; credentials doc archived 2026-12-01 → [archive/2025-12/NETWORK_SWITCH_CREDENTIALS.md](archive/2025-12/NETWORK_SWITCH_CREDENTIALS.md) |
| Doc/code standards · doc-structure law | [STANDARDS.md](STANDARDS.md) · [standards/doc-structure.md](standards/doc-structure.md) | the structure law is promoted tier-1 canon (from homelab's 2026-08-23 law) |
| UI/UX design rules | [UI-UX.md](UI-UX.md) | fleet-wide |
| Teaching design · glossary · platform pitch | [PEDAGOGY.md](PEDAGOGY.md) · [GLOSSARY.md](GLOSSARY.md) · [PLATFORM.md](PLATFORM.md) | |
| Guided learning ladder | [learn/README.md](learn/README.md) | Module 0 first |
| Shared shell libraries | [SHARED_LIBRARIES_GUIDE.md](SHARED_LIBRARIES_GUIDE.md) | |
| Audit tooling and plan | [../AUDIT_PLAN.md](../AUDIT_PLAN.md) · [../audit/README.md](../audit/README.md) | |
| Dated audits (frozen records) | [audits/](audits/) | newest: [2026-12-03-rule-contradictions.md](audits/2026-12-03-rule-contradictions.md) · [DOCUMENTATION_AUDIT_2026-12-01.md](audits/DOCUMENTATION_AUDIT_2026-12-01.md) |
| Probe history, live-state records | [state/](state/) · [../evidence/](../evidence/) | append-only, explicitly non-authoritative |
| Release history · license | [../CHANGELOG.md](../CHANGELOG.md) · [../LICENSE](../LICENSE) (Apache-2.0) | |
| Future ideas | [FUTURE_FEATURES.md](FUTURE_FEATURES.md) | intent, not commitment |
| Work queue | helpdesk tickets + `../ahab-config/queue/todo.txt` | law: `dundore-homelab/AGENTS.md` (**private estate repo** — access required); never a markdown file in this repo |

## Repo layout (directory → what it owns)

| Area | Owns |
|---|---|
| `roles/` `config-roles/` `playbooks/` | Ansible desired state; `roles/` is LAMP-era leftovers and `config-roles/` an uninitialized submodule, both per **D-29** |
| `modules/` + `MODULE_REGISTRY.yml` | module system **intent only** — `ls modules/` is empty until `git submodule update --init`, and every registry entry is `status: planned` |
| `inventory/` `config/` | inventory, variables, config templates |
| `lib/` `scripts/` `tests/` | shared shell, the audit/gate scripts the Makefile calls, local suites |
| `audit/` | Python audit tooling and its pytest suite |
| `evidence/` | proof — test output, probe logs, dated hygiene records |
| `docs/` | deeper reference, indexed by this file |
| `.github/` | contribution surface: issue forms, PR template, policies, CI workflow |

## Rules this map obeys

1. **One fact, one owner.** A fact repeated outside its owner is a defect; fix by pointing.
2. **No archived path is authoritative.** Rows may cite `docs/archive/` only as provenance.
3. **Derived beats copied.** Counts and lists come from commands (`make help`, `grep`, `ls`), not prose.
4. **This file stays ≤120 lines.** Guidance prose lives in the owners, not the map.
