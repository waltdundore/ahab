# AGENTS.md — rules auto-loaded into every agent session

Humans: this is machine context — read [README.md](README.md), then
[START_HERE.md](START_HERE.md). This file carries only what changes agent
behaviour in every session; everything else is on demand in the files at the end.

Ahab is the tier-1 **control repo** of a homelab program: program authority
([BLUEPRINT.md](BLUEPRINT.md)), module intent, gate scripts, Makefile/CI
templates. Site repos (tier 2, `../dundore-homelab`) carry inventory and site
roles; application repos (tier 3) carry only code.

## Branch and GitOps model

Trunk is `prod` / `dev` — **never assume `main`**; probe `git branch -r`. Work
lands on `dev` and reaches `prod` only through the gates below and the promotion
checks in [BRANCHING_STRATEGY.md](BRANCHING_STRATEGY.md), recorded in
[docs/PROMOTIONS.md](docs/PROMOTIONS.md). Commits stay local; push only when the
operator asks.

## Destructive-action gate

Before any destructive target (destroy, reap, reset, branch delete, live-host
apply): `make checkpoint` (requires `MSG="why"`), then `make safety-check` — it
fails while the tree is uncommitted; `make rollback-last` undoes the most recent
checkpoint. A decision you cannot make — security posture, irreversible data,
public DNS, credential custody — is **parked, never guessed**: file it in
`../dundore-homelab/docs/OPEN-QUESTIONS.md` with what it blocks, the options,
and your recommendation, then work an unblocked thread (BLUEPRINT law 8).

## Dogfood the make interface

Run everything through `make` — never raw `vagrant`, `ansible-playbook`, or
`scripts/*.sh`, in your work and in every doc example (`make install
MODULES=apache`, not `vagrant up`). `make help` lists the targets; `make
test-refs` fails if the Makefile or playbooks point at a missing file or target,
so verify a target before you cite it. Bare `make` resolves to `checkpoint`, and
any test run rewrites the tracked `.test-status` file — `git checkout --
.test-status` before committing.

## Running the tests

`make test` is the pre-commit gate (`test-nasa`, `test-security-standards`,
`test-integration-simple`, `test-refs`); `make test-workstation` runs the in-VM
suite; `make audit` runs the accountability audit.

## Where the rest lives

Authority order and live-state channels: [BLUEPRINT.md](BLUEPRINT.md) ·
[START_HERE.md](START_HERE.md) · `../dundore-homelab/docs/mcp-channels.md`.
Documentation law: [docs/STANDARDS.md](docs/STANDARDS.md) §2.3. Secrets and
agent credential discipline: [docs/SECURITY_MODEL.md](docs/SECURITY_MODEL.md).
Delegation (PM / builder / auditor):
`../dundore-homelab/.opencode/skills/spark-delegation/`. History (`docs/archive/`,
dated files) is never authority.
