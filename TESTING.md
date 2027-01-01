# Testing Guide

![Ahab Logo](docs/images/ahab-logo.png)

## Quick test

```bash
make test
```

## Verify a change

**Done is observable locally, not only in the workflow.** `make test` runs the legs the CI suite
runs (nasa · security-standards · integration · refs); `make audit` runs the accountability audit
over the code. [`.github/workflows/test.yml`](.github/workflows/test.yml) fires on push/PR to
`prod`/`dev` and **also** runs a bare repo-wide `ansible-lint` and an
`ansible-playbook --syntax-check` pass; locally `make test` runs `ansible-lint` only scoped to
`playbooks/*.yml`, and no local leg runs `--syntax-check` — so green here is a **subset** of the
workflow, not parity with it. Proof lands in [evidence/](evidence/).

**Secrets-guard blind spots (helpdesk #24429):** `scripts/ci/scan-secrets.sh` excludes
`*.md` files and scans only the working tree — it never scans git history. A green
secrets scan is therefore weak evidence, not proof; the known history exposure is
tracked in helpdesk #24305.

**The milestone pipeline is unfinished by design — read the red correctly.** `make milestone-1` is
the only built step; `milestone-2`…`milestone-8` exit non-zero via a shared helper ("not built
yet") — that failure means *the gate does not exist yet*, not *your change broke the gate*.
`make milestone-status` shows where the pipeline stands.

## Test status tracking

Every test run records status in `.test-status` (an **untracked, gitignored** local file — a
green run does not dirty the tree):

- **PASS**: version becomes promotable
- **FAIL**: previous passing version remains promotable

```bash
cat .test-status
```

## Promotion rules

**CRITICAL**: only promote versions that pass ALL tests.

1. Run `make test`
2. If PASS → commit is promotable
3. If FAIL → fix issues; the previous passing commit remains promotable

## Manual testing

```bash
make test-nasa           # NASA standards only
make test-integration-simple  # integration tests only (no VM required)
# property tests: make test-property (9/12 pass; 3 honest reds pending product/
#   policy decisions — see the NOTE in the test-property target)
#   or run directly: bash tests/property/test-<name>.sh
./tests/property/test-parnas-principle.sh   # Parnas principle test only
make test-shellcheck     # shellcheck ratchet only — fails on NEW findings vs .shellcheck-baseline (parse errors SC1072/SC1073 always hard-fail, never baselineable)
make test                # full suite (incl. the shellcheck ratchet)
```

Test phases: **NASA Power of 10** (code quality, security, standards) → **Property tests**
(architectural principles: Parnas, DRY) → **Integration** (Docker, Apache, actual deployment).

## Property tests

### Parnas's information-hiding principle

**What it tests:** alternatives (modules, OS versions) are managed in exactly one place, so adding
a module or OS version means updating one file.

**Single sources of truth:**
- `MODULE_REGISTRY.yml` — all available modules
- `inventory/group_vars/` and role defaults — configuration (OS versions, VM settings).
  *(`ahab.conf` was never created; the config rows in the doc map record its removal 2026-09-28.)*

**Quick fix checklist:**
1. Don't hardcode module lists — read from `MODULE_REGISTRY.yml`
2. Don't hardcode OS versions — read them from inventory/group_vars or role defaults
3. All referenced modules must exist in `MODULE_REGISTRY.yml`

Deeper reference: [docs/development/PARNAS_QUICK_REFERENCE.md](docs/development/PARNAS_QUICK_REFERENCE.md)
(the long-form guide is archived at `docs/archive/2025-12/PARNAS_PRINCIPLE_GUIDE.md`).

## Troubleshooting

**Tests fail?** Check `.test-status` for the last passing version, fix, re-run `make test`, and
only promote on PASS.

**Need to rollback?**
```bash
grep PROMOTABLE_VERSION .test-status   # last passing commit
git checkout <commit>
```
