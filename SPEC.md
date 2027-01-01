# Ahab — Control Repository Specification

> Laws: GitOps canon = `dundore-homelab@prod:docs/standards/gitops-2026-09-10.md`; ahab adaptation = BLUEPRINT process law 6. Canon wins; never restate (DRY). Enforced by `bin/law-gate.sh` (in homelab).

**STATUS: DRAFT (pending user review)** · 2026-09-09 · Plan: `feature_ahab-control-repo-foundation_20260909_b993`
**Doc layer 2 of the hierarchy in BLUEPRINT.md — design only; status/truth lives there, values live in code.**

## 1. Purpose

Ahab (**A**utomated **H**ost **A**dministration & **B**uild) is the control repository for
all Dundore infrastructure. A host runs one command and gets: OS baseline, service
account, Docker, and the assembled stack declared by its site repo.

The composition law:

```
ahab + dundore-homelab  = dundore.net   (fleet + services)
ahab + aitora           = aitora.org    (AI Tor Archive — magnet-first model/dataset platform, vLLM tutorials + recipes)
ahab + geekend          = geekend.org   (school/community tech lab)
```

Ahab provides the machinery; site repos provide inventory, service roles, and DNS.

## 2. Layer Model & Contracts

### Layer 0 — Bootstrap (Vagrant-tested, then bare metal)
Universal project workflow (every org, every machine, no exceptions):

1. **Test**: `vagrant up` a Fedora cloud-image VM; run L0 roles against it.
2. **Bare metal**: run the *same roles* against the physical host (vagrant user used
   only for first-touch, then removed).
3. **Only then** install the site's ansible repo (Layer 1/2 content).

Deliverables of L0 (the *bootstrap contract*):
- `ansible_user` service account + `~/.ssh/id_ansible_user` + agent forwarding (`svc_deploy`/`wdundore`/`waltdundore`/`root` direct use prohibited — per fleet naming law)
- dnf baseline, firewalld, SELinux policy, timezone/hostname (`base` enforces `node_fqdn` + `/etc/hosts`)
- python interpreter, Docker + compose plugin, git
- control-node extras (ansible-core, collections from `collections/requirements.yml`) when `role: control`

**Rule: L0 lives only in ahab.** Duplicates in dundore-homelab (`bootstrap`, `base`,
`fedora-baseline`), aitora (`system_prep`, `ansible_user`), geekend, and ahab's inline
`provision-workstation.yml` tasks are consolidated into `ahab/modules/bootstrap/`
(P4). Each extraction is proven in Vagrant first; evidence committed to
`docs/evidence/`.

### Layer 1 — Ahab core (this repo)
- Module system (§3), site manifest (§4), runner entrypoints (`site.yml`, per-module playbooks)
- Inventory staging (§5)
- Audit/test scaffolding (existing Makefile + audit scripts, retained)

### Layer 2 — Site repos (git submodules under `sites/`)
Each site repo contributes: `inventory/`, `roles/` (service layer), `dns/` (DNSControl),
and an `ahab-site.yml` manifest (§4). Site repos contain **no** L0 logic.

### Layer 3 — Content repos (developer tier)
Per BLUEPRINT.md "Portability Contract": applications never touch layers 0–2.
Developers edit and publish only their content repo (`make env` composes the
workspace); publish triggers the webhook CI chain (M6). The "mentions a hostname,
secret, or org name?" test decides file ownership across all layers.

Submodules replace symlinks (`dundore-homelab/dns -> ../dundore-dnscontrol/` works
locally but breaks on fresh clone). `git clone --recursive` must yield a fully working
tree.

## 3. Module System (rewrite)

### 3.0 Repo estate — verified map & disposition (probed 2026-09-10; evidence BLUEPRINT)

All repos below EXIST (an earlier revision of this SPEC wrongly called them
fiction — they were never imported, not absent). Dispositions:

| Repo | What it actually contains | Verdict | Disposition |
|---|---|---|---|
| `ahab` | this repo — machinery (tier 1) | canonical | evolve per this SPEC |
| `ahab-modules` | originally: only `apache/module.yml` (docker-compose style) + `INITIALIZE.md` cruft | superseded — **reversed by the §3.1 operator ruling 2026-09-17: ONE shelf repo, this one** | keep as the cartridge shelf; live as the `modules/` submodule — do not archive |
| `ahab-module-common` | one `common` role + config.yml (pre-L0-consolidation baseline) | superseded by bootstrap (§2) | fold role into `modules/bootstrap/`, archive |
| `ahab-module-docker` | copy of module-common (2-file diff) — **no docker role** | fiction by name | archive |
| `ahab-module-{apache,php,mysql,postgresql,nginx,redis,wordpress,nextcloud}` | DO NOT EXIST (8 of 9 registry targets) | fiction | delete from `MODULE_REGISTRY.yml` |
| `ansible-config` ≡ `ahab-config` | byte-identical twins (tree `d9e9a6f`); thin `dev/prod/config.yml` | tier-2 values → belong in site repos | canonical: `ahab-config`; archive twin; content migrates to `sites/*/` then even ahab-config retires |
| `ansible-inventory` ≡ `ahab-inventory` | byte-identical twins (tree `a4ee60f`); `*.example` hosts only | superseded by §5 seed staging | canonical: `ahab-inventory` (seed staging home); archive twin |
| `ahab-secrets` | examples (correct `REPLACE_*` tokens) + scripts; **one script embeds plaintext pwds (D-19)** | canonical secrets *reference* repo (real vault stays on /nas, D-06) | fix D-19, keep private, submodule on control nodes only |
| `scripts` | 2023 personal scripts (chrony dup, ssh/rsync wrappers) | dead | archive |
| `context` | GitHub agentic-workflow platform (marketplace, ~50 CI workflows) — model-as-developer reference | separate concern | keep; harvest workflow-gate patterns for §8 |
| `aitora` | pushed (origin `prod` @ `ecf02e6`; trunk renamed production→prod per branch law) | site repo (submodule later, §4) | M4 |
| `athensarea-content` | content tier | content repo | M5 |

**Naming law (decision 2026-09-10, PM):** `ahab-*` names are canonical;
`ansible-*` twins are archived (GitHub archive = read-only, lossless) after a
redirect README commit — no repo is ever deleted, git history is the backup.

### 3.1 Modules are directories on the cartridge shelf, not repos

The 2024 design (one GitHub repo per module, `MODULE_REGISTRY.yml` pointing at
`ahab-module-*`) is **retired**: verified above — 8 of 9 per-module repos never
existed and the 9th is a mislabeled copy. Repo-per-module was repo sprawl.

**Operator ruling 2026-09-17 (shelf reconciliation):** ONE shelf repo —
`ahab-modules` — is the **cartridge shelf**, mounted as the `modules/`
submodule of ahab (`.gitmodules`). Modules are directories *on the shelf*
(`ahab-modules/<name>/module.yml`), visible inside ahab at
`modules/<name>/module.yml`. "Never per-module GitHub repos" stands: one
shelf holds many cartridges; no repo per module. The reverse direction
(workspace repos mounting ahab itself as a SHA-pinned submodule) is the
template/M6 model — both directions are canon.

New design — directory-based modules on the shelf, mounted at `ahab/modules/`:

```
ahab/
  modules/            # ← submodule: ahab-modules (the cartridge shelf)
    bootstrap/        # L0 (module.yml, roles/, playbooks/)
    docker/
    traefik/
    nfs/
    netbox/
    uptime-kuma/
    postgres/         # fresh shared role when needed (not the stale 2024 one)
    ...
    <name>/module.yml # manifest
```

`module.yml` manifest:
```yaml
name: netbox
version: 1
roles: [netbox]            # roles/ dirs owned by this module
playbooks: [provision-netbox.yml]
requires: [docker, traefik]  # dependency order; ahab refuses to enable if missing
status: experimental|stable
```

Enablement is per-site (§4), never global. Modules may originate in a site repo and be
*promoted* to ahab when a second site needs them (netbox stays in dundore-homelab until
then; `docker`/`traefik`/`bootstrap` promote immediately — every site needs them).

## 4. Site Manifest

Each site repo root carries `ahab-site.yml`:

```yaml
site: dundore.net
repo: https://github.com/waltdundore/dundore-homelab.git
dns: dns/                      # DNSControl dir relative to site root
modules:                       # ahab modules enabled for this site
  - bootstrap
  - docker
  - traefik
  - nfs
local_roles: roles/            # site-specific service roles (kuma, authentik, ...)
```

`scripts/ahab-compose.sh` resolves registry + manifests → generates `ansible.cfg`
`roles_path`, group layout, and tags. Nothing runs without a manifest.

## 5. Inventory Staging (NetBox SSoT)

- **Stage A — seed**: `sites/<site>/inventory/seed/` static files. Used only for L0/L1
  and to provision NetBox itself (chicken-and-egg).
- **Stage B — SSoT**: `netbox.netbox.nb_inventory` plugin (`enable: true`, token from
  NAS/vault path, `strict: true`) generates all inventory. Seed files are then frozen
  with a header: `# SEED ONLY — host data lives in NetBox`.
- NetBox record hygiene precedes the switch: tags/roles drive plugin groups
  (`env:prod`, `arch:x86`), never hostname guessing.
- Prereq: d701/sager dev↔prod truth must be correct in seed inventory before any NetBox
  import (P1).

## 5.5 GitOps Deployment Contract (the "update-after-push" path — law 6)

This is the contract that answers *"we push, then what? how does the host get the
new code, and are its prerequisites guaranteed?"* — the path never tested to
sager. It is the reason a host (sager) can be missing the whole ahab tree: today
there is **no codified path** that lays ahab + site repo + secrets + L0
prerequisites onto a box. This section defines the single such path; law 0 says
it must rebuild a blank box from Git alone.

**Controller (re-based 2026-12-02, operator ruling — AWX retired):** the LLM
orchestrator on d701 (pi.dev harness + agents, config `~/.pi`) wrapping
`ansible-runner` / the `ansible-playbook` CLI — see BLUEPRINT law 6 for the
full contract (three-repo `--ff-only` scope: ahab, dundore-homelab,
dundore-dnscontrol; allowlisted playbook tool; NetBox `nb_inventory` dynamic
inventory; Kuma webhooks as the actual-state trigger). The controller, not a
human, runs convergence.

**Unreconciled alternative (open as of 2026-12-17):** helpdesk #24416/#24070 name
"ahab `config_pull`" — not this orchestrator — as the post-AWX replacement (and measure
AWX still running on the hub). The two designs are unreconciled and **neither exists in
code** (§7 P7 = NOT STARTED; no `config_pull` implementation in this repo). The operator
chooses the canon; until then both are unimplemented designs and neither may be cited as
"the" deploy path.

**Deploy sequence (every target: sager, d701, rpi):**
1. **Webhook** — GitHub push to the promotion branch (and Kuma actual-state
   alerts) fire the orchestrator's webhook endpoint; the orchestrator runs
   `git pull --ff-only` in the three parent repos and carries the pulled
   commit SHA into `git_ref`. No SHA is ever typed by hand.
2. **L0 gate (idempotent)** — bootstrap module (§2) asserts `ansible_user`,
   keys, dnf/apt baseline, python, Docker+compose, git, `/nas` mount (D-02/D-06).
   A box with no ahab tree here gets one cloned fresh; there is no "manual clone."
3. **Lay the tree** — ahab clone + `git submodule update --init --recursive`
   (site repos are submodules under `sites/`, §2 layer 2), pinned to `git_ref`.
   No symlinks (§ law 6); fresh clone must be complete.
4. **Manifest resolve** — `ahab-site.yml` (§4) → `ahab-compose.sh` generates
   `roles_path`/groups/tags. Nothing runs without a manifest.
5. **Converge** — `site.yml` + module playbooks, `--check --diff` first in dev,
   then apply in prod (promotion gates in BLUEPRINT).
6. **Prove** — kuma monitor registered/refreshed (law 2); drift scan scheduled.

**Prerequisites are code, discovered not remembered** (law 0): every software
package, DB, directory, secret, and file a role consumes must be created by an
upstream role/module or the run fails LOUDLY (no silent manual prep). The
Vagrant fedora43 box is the proving ground: a blank box → full stack from Git
alone is the acceptance test for this section. Every gap we hit in Vagrant is a
bug **in code**, fixed in code, not in a human's memory.

**Drift detection:** scheduled `--check` scan → kuma alert; a drift scan without
a monitor does not exist (law 2).

**Secrets:** vault-encrypted in Git; vault password only at the D-06 canonical
`/nas` path; generators emit `REPLACE_ME_*`/`openssl rand`, never plausible
literals (D-19). The runner decrypts at runtime via `--vault-password-file`
(values canonical in OpenBao; `NETBOX_TOKEN` enters through the environment) —
nothing in shell history (D-20) and nothing on argv.

## 6. Current Facts & Corrections

- **d701 = production, dundore-sager = development** (user law, 2026-08-18). Inventory
  flip `699e6bf` + DNS flip `d9c8465` **PUSHED & LIVE** (dig-verified, BLUEPRINT
  2026-09-09) — d701→prod(.10), sager→dev(.15). P1 now = netbox record hygiene, not
  the flip itself.
- **sager is UNLOCKED & MANAGED** (BLUEPRINT B-002, audited 2026-09-10: `ansible_user` +
  `service_id` live, hostname-probed); **hub (asus-llm) remains unmanaged** — console
  key-inject is the one physical step left (B-002 recipe). §5.5's deploy path still does
  not exist, so no "update after push" claim is possible until it lands.
- **AWX is RETIRED (operator ruling 2026-12-02)** — it was the intended GitOps
  controller (LIVE on LAN :8043 when last probed 2026-09-11, B-014/D-53), but it
  was never codified (D-20), was measured unreachable 2026-11-17 (homelab
  CONTEXT §7), and is now removed from the architecture rather than repaired.
  §5.5's controller is the d701 orchestrator (pi.dev harness + ansible-runner);
  the D-20 codification debt no longer gates the controller leg.
- `dundore-homelab/.gitmodules` declares an uninitialized `dns` submodule while `dns/`
  is a symlink — reconcile in P5.
- **RESOLVED 2026-10-09 (operator decision)**: ahab is **Apache-2.0** — OSI open
  source with an explicit patent grant, which satisfies this program's
  dogfood/open-source-only law. Relicensing off the earlier non-commercial license
  was **a prerequisite of M1, not an open question**, and is now satisfied —
  **B-011** is closed in BLUEPRINT.
- NetBox is **not yet deployed** (M3). Desired placement per D-50: DEV box first,
  promoted to prod — the hub is orchestrator-only, never a service host. Ahab then
  consumes the prod NetBox for inventory (M3 flip); `token_path` must move from
  `/nas/secrets/...` hardcode to a vault lookup (P5).

## 7. Roadmap

| Phase | Deliverable | Status |
|---|---|---|
| P1 | d701/sager inventory + DNS flip | ✅ DONE (pushed, live; flip pair audited PASS, scoped 2026-09-11 — homelab `docs/audits/2026-09-11-queue12.md`; history `docs/state/PROBED-2026-09.md`) |
| P2 | This SPEC.md accepted + license decision (B-011 — **DECIDED** Apache-2.0, operator ruling 2026-10-09) | SPEC draft below; license leg closed |
| P3 | `waltdundore/aitora` pushed | ✅ DONE (origin `prod` @ `ecf02e6`, live-probed 2026-09-11) |
| P4 | Directory modules + unified bootstrap extraction (Vagrant evidence) | pending SPEC |
| P5 | Submodule wiring (`sites/`, dns), `enable: true` NetBox inventory | pending SPEC |
| P6 | aitora.org zone in dundore-dnscontrol | pending registrar |
| **P7** | **GitOps deploy path (§5.5): PR-gate CI → orchestrator webhook (d701, pi.dev harness) → ansible-runner converge of a blank host from Git → kuma** | **NOT STARTED; re-based 2026-12-02 (AWX retired — B-002/B-014/D-20 no longer gate this); remaining gates: NetBox live for `nb_inventory` (M3), D-16 (twin-archive wiring; B-013 naming decided)** |

## 8. Out of Scope

Building the aitora.org app (catalog/swarm/web), NetBox data migration itself,
geekend.org domain until the lab graduates, GUI (`ahab-gui`) integration.

## 9. Static-analysis backlog, disposition (2026-09-29, PM bookkeeping)

The operator supplied ahab's open analyzer alerts on 2026-09-29. GitHub's code-scanning API returns
`403 Code scanning is not enabled for this repository`, so the alerts come from a third-party analyzer
and suppressions must be filed in that UI, not from the CLI. Full verdict table:
`docs/audits/ahab-static-analysis-triage-2026-09-29.md`.

| Alert | Sites | Disposition |
|---|---|---|
| weak hash, `md5sum` in the duplicate detectors | `scripts/ci/check-duplicate-code.sh:71`, `check-duplicate-docs.sh:53` | **Substantively false positive** — a dedup key, no security property. Switched to `sha256sum` only because it is zero-risk and silences the class; contingent on nothing persisting a 32-hex digest |
| "hashing data is safe here" | `scripts/docs/components/lib/git_analyzer.py:588` | **False positive, left alone deliberately.** `hashlib.md5(repo_url)` builds a *filename slug*; changing the digest renames generated doc artifacts. Behaviour change nobody asked for |
| path traversal via LLM-supplied CLI args | `requirements_parser.py:77`, `generate-docker-compose.py` | **False positive class** — build-time CLIs whose argument *is* a path; no privilege boundary. Conditional on the caller grep in the audit doc; a real untrusted-input path there is escalated, not self-fixed |
| pip without `--only-binary :all:` / unlocked | `.github/workflows/test.yml:25`, `scripts/validators/Dockerfile:22`, `scripts/ci/scan-dependencies.sh:39`, `tests/test-docker-compose-generation.sh` | **Real.** `--only-binary :all:` added; pinned only where a pin already existed in-repo (`ansible-lint==25.12.2` was already pinned at test.yml:25). Missing pins are the operator's to supply, not invented here |
| redirects not disabled | `scripts/ci/scan-dependencies.sh:90` | **Real.** Trivy key download was `wget \| sudo apt-key add -` — deprecated mechanism, unbounded redirects. Moved to `signed-by=/usr/share/keyrings/trivy.gpg` + `--max-redirect=1` |
| "granting access to others" | 10 sites, all `mode: "0644"`/`"0755"` | **False positive.** Correct POSIX defaults for files and directories. No change |

**Separate and more important than any of the above:** CI is the gate that makes every
disposition above enforceable — it executes on each push to `prod`/`dev` (`test.yml` on
`ubuntu-latest`, 1-2 min). Run status is live state and is deliberately not restated here
(derive, don't copy): read it with `gh run list` or at
<https://github.com/waltdundore/ahab/actions>. The dated status copy that lived in this
section went stale within weeks and was removed on 2026-12-17.
