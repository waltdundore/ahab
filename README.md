<!-- STATUS: active · LAST AUDIT: 2026-12-01 (estate doc audit: docs/audits/DOCUMENTATION_AUDIT_2026-12-01.md) · EXPIRES: 2027-03-01 -->

# Ahab — Automated Host Administration & Build

Ahab is the **tier-1 control repo** of a 3-tier homelab program: it holds the program authority
([BLUEPRINT.md](BLUEPRINT.md)), the module system's intent, gate scripts, and Makefile/CI templates.
Site repos (tier 2: [`../dundore-homelab`](../dundore-homelab/README.md) for fleet inventory and roles,
[`../dundore-dnscontrol`](../dundore-dnscontrol/README.md) for DNS zones) carry site specifics;
application repos (tier 3) carry only code. The placement test is
[BLUEPRINT.md § Portability Contract](BLUEPRINT.md). Tier 1 holds machinery as **intent, not a working
tree** — **D-29** records that `../dundore-homelab` runs the live machinery today.

> **Agents and models: your entry doc is [AGENTS.md](AGENTS.md).** Read it before acting here.
> This README is the human door; it stays a router on purpose.

## Start here

| You are… | Read |
|---|---|
| new, want the guided front door | [START_HERE.md](START_HERE.md) — choose your door: curious · operator · contributor · site owner · agent |
| learning by doing, empty box → provable rebuild | [docs/learn/README.md](docs/learn/README.md) — the ladder, Module 0 first |
| here for the payoff: what you actually get | [docs/PLATFORM.md](docs/PLATFORM.md) |
| blocked on an unfamiliar word | [docs/GLOSSARY.md](docs/GLOSSARY.md) |
| asking what is true, next, or blocked | [BLUEPRINT.md](BLUEPRINT.md) — mission, laws, milestones, drift register. Not written there with evidence → not true |
| asking which doc owns a fact | [docs/DOCUMENTATION_MAP.md](docs/DOCUMENTATION_MAP.md) — the altitude index (rebuilt 2026-12-01) |
| designing this repo's layer | [SPEC.md](SPEC.md) |
| asking what is up **right now** | the site's public Uptime-Kuma status page — live monitors, not prose |

## Run it — read this first

**Plain `make` here does not print help — the default goal is `checkpoint`**, which on
`make checkpoint MSG=…` runs `git add -A` + `git commit` + `git tag`: it silently commits the
**whole tree** (Makefile:11 includes [Makefile.safety](docs/development/Makefile.safety); confirmed by
dry-run). Never run bare `make` "to see what happens"; name the target.

```bash
make help                  # the target list — the only source of truth for targets
make check-prerequisites   # read-only: the tools this Makefile shells out to
make test                  # local test legs — a subset of CI; a green run dirties .test-status
```

- **Mutates the machine:** `install-prerequisites`, `bootstrap` (clones the four-repo estate),
  `install` (`vagrant up`), `network-switches`, `setup-secrets`.
- **Mutates git:** `checkpoint MSG=…` (whole-tree commit — and the default goal);
  `rollback-last` (**unguarded `git reset --hard`**); `clean` (destroys the workstation VM).
- **Read-only by name:** `help`, `check-prerequisites`, `status`, `milestone-status`,
  `show-checkpoints`, `safety-check`, `check-secrets-access`.

Pre-run gotchas on a fresh box (dangling fourth checkout, uninitialized submodules, CI/local drift):
[docs/PREREQUISITES.md](docs/PREREQUISITES.md). How to verify a change, and how to read the
unfinished milestone pipeline's red: [TESTING.md](TESTING.md).

## Invariants

- **Promotion is one direction**: `dev → prod`, never the reverse — [BRANCHING_STRATEGY.md](BRANCHING_STRATEGY.md) carries the incident.
- **Every inconsistency takes the register path**: register → fix → converge → audit → close ([BLUEPRINT.md § Convergence Law](BLUEPRINT.md)); look ids up live: `grep -n 'D-55' BLUEPRINT.md`.
- **Derive, don't copy**: counts, target lists, and module state are read from the tree (`make help`, `MODULE_REGISTRY.yml`), never inlined into prose — an inlined copy is what drifts (**D-45**).
- **`docs/archive/` is the retired set** — read-only provenance; the live doc is the truth.

## Recover

- Before destructive work: `make safety-check`; save state deliberately with `make checkpoint MSG="why"` (stages the whole tree).
- `make rollback-last` hard-resets to the last `checkpoint-*` tag with no prompt — look first with `make show-checkpoints`.
- `make clean` destroys the workstation VM only; git history is untouched.

## Deeper

| You need… | Read |
|---|---|
| development rules (canonical, binding) | [DEVELOPMENT_RULES.md](DEVELOPMENT_RULES.md) |
| directory layout and what owns what | [docs/DOCUMENTATION_MAP.md § Repo layout](docs/DOCUMENTATION_MAP.md) |
| machine setup, production, releases | [docs/PREREQUISITES.md](docs/PREREQUISITES.md) · [docs/PRODUCTION_SETUP.md](docs/PRODUCTION_SETUP.md) · [docs/PRODUCTION_DEPLOYMENT.md](docs/PRODUCTION_DEPLOYMENT.md) · [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md) |
| the secrets repo: layout, access | [docs/SECRETS_ARCHITECTURE.md](docs/SECRETS_ARCHITECTURE.md) |
| consuming the `dundore.ahab` collection | [galaxy.yml](galaxy.yml) (version, collection dependencies) · `roles/<name>/README.md` (each role's contract and knobs; the role set is `ls roles/`). Sites pin a git tag and call roles by FQCN, e.g. `dundore.ahab.service_account` |
| module system | [MODULE_REGISTRY.yml](MODULE_REGISTRY.yml) is the intent; the prose docs are retired to [docs/archive/module-system/](docs/archive/module-system/) until an implementation exists |
| doc & code standards, doc structure law, UI/UX, teaching design | [docs/STANDARDS.md](docs/STANDARDS.md) · [docs/standards/doc-structure.md](docs/standards/doc-structure.md) · [docs/UI-UX.md](docs/UI-UX.md) · [docs/PEDAGOGY.md](docs/PEDAGOGY.md) |
| network switches | [docs/NETWORK_SWITCHES.md](docs/NETWORK_SWITCHES.md) |
| security model, vulnerability reports | [docs/SECURITY_MODEL.md](docs/SECURITY_MODEL.md) · [.github/SECURITY.md](.github/SECURITY.md) |
| to contribute | [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md) · [.github/PULL_REQUEST_TEMPLATE.md](.github/PULL_REQUEST_TEMPLATE.md) |
| audits, past probes, live state | [docs/audits/](docs/audits/) · [docs/state/](docs/state/) (append-only, not authoritative) · [evidence/](evidence/) |
| release history · license (Apache-2.0) | [CHANGELOG.md](CHANGELOG.md) · [LICENSE](LICENSE) |
