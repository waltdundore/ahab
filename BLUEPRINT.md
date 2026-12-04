# BLUEPRINT — Program Master Record

**This file is the single source of truth for direction, milestones, audited
state, and blockers.** If it is not written here with evidence, it is not true.
Updated by the project manager; only **spark-auditor** may set status `AUDITED`.
Statuses: `UNVERIFIED` → `LIVE-PROBED` (PM, evidence linked) → `AUDITED` (spark-auditor PASS).
Plan tool id: `feature_ahab-control-repo-foundation_20260909_b993` (execution detail only).

> **The two-minute version.** ahab is the platform — the Ansible + Vagrant machinery that
> builds and tests hosts. Site repos (dundore-homelab) hold the values; modules (geekend,
> student projects) plug in. What the fleet *should* be lives in **NetBox**; what it *is*
> doing lives in **Uptime Kuma**; how to get from one to the other lives in **git**. Ask
> those, not this page. This page keeps the laws, milestones and blockers; the registers
> it governs (D-xx drift rows, the audit queue) are in [docs/registers/](docs/registers/).

## Truth Hierarchy (operator ruling 2026-09-11)

**NetBox prod = the overall SSoT** (IPAM, inventory, assets — machines and their
addresses). **Uptime-Kuma  = the auditor SSoT** (ping/monitor/service-test evidence —
extends kuma-first law 2: audits run against kuma, not against docs). **Git = SSoT for
code/desired state only** — every commit follows the GitOps canon
(`dundore-homelab/docs/standards/gitops-2026-09-10.md`; canon wins on
conflict — see law 6).

**Reaffirmed & elevated 2026-09-12 → law 12 (Delta law):** NetBox is the
**planner's voice** (desired state), Uptime-Kuma the **auditor's answer**
(current state) — the program's eyes, ears, and mouth. The method is working
the DESIRED → CURRENT delta: every plan names its desired-state row, every
audit answers with a monitor rather than prose, and the documentation narrates
that loop step by step for the human and the model alike.

**Sentry = the application error/trace channel** (adopted 2026-09-11): a third MCP
context-channel, complementing Uptime-Kuma without replacing it — kuma answers "is it
up," Sentry answers "why did it throw." Per the Framework/module law (§Portability
Contract) Sentry is **ahab machinery**, never per-repo hand-wiring: ahab owns the single
Sentry integration + the DSN-from-vault injection; each site module only *enables and
parameterizes* it (supplies its vaulted DSN). The MCP server is scaffolded now and the
org is empty by design until services run with a provisioned DSN; the machinery is
vagrant-gated → see D-28.

## Mission & Composition Law

Ahab = control repo; common code lives ONCE in ahab. Site repos contribute only
custom inventory, DNS, and site-specific roles:

```
ahab + dundore-homelab      = dundore.net
ahab + aitora               = aitora.org    (AI Tor Archive — magnet-first model hub, vLLM tutorials/recipes)
ahab + geekend              = geekend.org
ahab + athensarea           = athensarea.net
ahab + whitecountyschools   = whitecountyschools.net
```

Process laws (non-negotiable):
0. **Dogfood law**: Always use project tools (make, ansible playbooks, scripts) rather than writing new ones we need to test the whole stack — every prerequisite, every config — must
   rebuild a **blank-slate bare-metal machine** from this code alone. Vagrant is
   the clean-slate testbed that proves it: we run OUR OWN workflow on a virgin
   box, so every gap in the prerequisites is something WE experience, and the
   fix goes into code, not into a person's memory. Fully open source, infra-as-
   code, ground up — no manual steps are allowed to exist.
1. **Ground-up**: vagrant gate → test → deploy; nothing physical untested.
2. **Kuma-first**: bring up uptime-kuma; every subsequent item is verified BY kuma. Dev checks prod, prod checks dev, pi voter checks both and owns the only outbound alert. A service without a monitor does not exist.
3. **Hospitality law (bootstrap UX)**: infrastructure exists for people, and the
   README.md  moment is first contact — it must land viscerally, not clinically.BLUEPRINT.md must be read
   Every interactive space an operator or visitor touches (runbooks, dashboards,
   the kuma **public status page**, alert copy, CI output) is bound by
   `ui-ux.md` — its scope law already says so. Validate the human: the runbook
   speaks *to* them, names what they just accomplished, and tells them why each
   gate protects *them*; an alert at 2am is a human talking to a human; RED on
   the status page must read "we're on it," never silent and never blaming.
   Rigor is how we love them; warmth is how they know.
4. **AUDITED ≠ done**: only spark-auditor grants AUDITED.
5. Builder subagent receives fully-factored specs only; it must query the PM on any ambiguity. PM executes small tasks directly.
6. **GitOps law (adopted 2026-09-10)** — Git is the single source of truth for ALL
   infrastructure; we treat every model/operator as a remote developer and
   over-communicate through versioned artifacts
   (canon: `dundore-homelab/docs/standards/gitops-2026-09-10.md`, verbatim article
   alongside it — this section is ahab-specific adaptation; canon wins on conflict,
   incl. 2026-09-10 rulings: trunk ∈ {prod, dev}, OpenBao = single source of
   secrets, Gitea = forge of record):
   - **Every change is a commit.** No state exists on a machine that was not
     converged from a commit (extends Convergence Law). Commit messages and file
     headers carry the *why*; every file must be readable cold by a stranger
     (Purpose / Owner / Consumes / Affects header where context is lacking).
   - **PR gates before merge:** yamllint + ansible-lint + `--syntax-check` +
     `--check --diff` against vagrant staging. Merge is the deploy trigger.
   - **Automated deployment:** merge to the promotion branch fires a webhook →
     **AWX on asus-llm (hub)** is the GitOps controller — Projects (SCM,
     update-on-launch), Job Templates with native GitHub webhook endpoints,
      schedules for drift scans. AWX-on-hub presence is probe-confirmed
      (B-014: LAN :8043 `/api/v2/ping` 200 — the earlier "no port exposed"
      reading was FALSE). **Operator ruling 2026-09-12: the hand-built control
      plane was never intended state — everything, including the hub's whole
      setup (AWX, Jenkins, Gitea, the workflow), is recreated from code "over
      and over and repeatedly exactly the same" (D-20).** Fallback runners: Gitea
     Actions / Jenkins (M6). Host-side convergence uses the existing
     `repo-git` ansible-pull primitive + `repo_freshness`. Hosts update
     themselves from Git; nobody hand-pushes.
   - **Drift detection is a scheduled scan** (`--check` mode) reporting to kuma —
     law 2 applies: a drift scan without a monitor does not exist.
   - **Secrets:** vault-encrypted files live in Git; the vault password lives
     only at the D-06 canonical path (`/nas/secrets/ansible/vault_pass`).
     Plaintext password literals are banned *even in examples* if plausible —
     generators emit random material or explicit `REPLACE_ME_*` tokens.
   - **Rollback = `git revert` + merge** (the pipeline does the rest); infra
     releases are semantically tagged. Hotfix = `hotfix/*` branch, single
     expedited approver, emergency rationale in the commit message.
   - **Context economy:** each doc owns one altitude (doc hierarchy §Doc-layer
     table is binding); thin entrypoints (`AGENTS.md`/README) link, never copy,
     so each model tier sees only what its layer owns.
   - **Symlink law:** symlinks are disposable local conveniences; anything that
     must survive a fresh clone is a git submodule, never a symlink.
7. **Gate law (adopted 2026-09-11, operator ruling)** — every change passes a
   two-tier gate before landing on trunk:
   - **Tier A — mechanical, every commit:** law-gate (conflict markers, secret
     literals, branch law) + lint + syntax must be enforced by the FORGE, not by
     discipline. Branch protection on trunk (`prod`/`dev`) refuses direct push
     and refuses merge on red checks. Enforcement today = GitHub (teeth pending
     B-015/B-016); Gitea inherits at initialization.
   - **Tier B — spark-auditor, every milestone event:** no BLUEPRINT row moves
     to `LIVE-PROBED`/`AUDITED`, and no SSoT status line changes, without a
     filed spark-auditor verdict in `evidence/`. PM dispatches the auditor
     **as part of the event** — audits are never deferred to a backlog.


8. **Question law (adopted 2026-09-11, operator ruling)** — a decision the PM cannot
   make (security posture, irreversible data, public DNS / prod-affecting, credential
   custody) is **parked, never idled on**: file it in `dundore-homelab/docs/OPEN-QUESTIONS.md`
   (sole home for pending questions) with what it blocks, the options, a PM recommendation,
   and what work continues meanwhile; then immediately continue an unblocked thread. Parking
   a question must never stall the program, and never silently widen scope instead.

9. **Loop law (adopted 2026-09-11, operator ruling after the estate sweep)** — a standing promise
   needs a standing check: every invariant asserted in code or docs (links alive, keypair hashes
   equal vault↔repo↔authorized_keys, registry↔disk, mountpoint-is-a-mount, config-has-a-code-home,
   branch-foldability measured by 3-dot diff, repo-freshness lint) gets an executable verifier that
   RUNS ON A SCHEDULE and reports to kuma — a failure nobody can see is a second failure. The
   rot-scan playbook + monitors are the vehicle; the lab gate itself is under check (a gate that has
   never run is rot). Whack-a-mole of findings is the symptom; the missing loop is the defect.

10. **Students-first law (operator ruling 2026-09-11; reinstates the legacy
    `DEVELOPMENT_RULES.md` value system at layer 1 — "that soul got lost
    somewhere, so it's written down now")** — the entire philosophy, three
    words: **STUDENTS FIRST**. The documentation IS the product: the customer
    experience and the operator interface are the same surface, and we never
    again let the learning surface rot while the machinery advances. Every
    human-facing artifact (entrypoints, knowledge base, runbooks, dashboards,
    alert copy, CI output) is audited and refactored in place against three
    pillars:
    - **Student Achievement** — the user can use the product effectively.
      Audience bar: an **8th-grade CS student** follows it. If they cannot, the
      surface is defective — never the student.
    - **Organizational Effectiveness** — efficient? elegant? conventional?
      Better than anything Apple would ship: the premium experience is the
      baseline, not an upsell ("one more thing" is a deliverable).
    - **Relationships and Perceptions** — the customer is our biggest advocate;
      taking care of them is the mission, and marketing is part of caring, so
      marketing tells the truth (a fake green badge is a pillar violation,
      not a typo).
    **Dogfood clause** (teeth on laws 0+6): we use exactly what they use —
    infrastructure happens through `make` targets and Ansible convergence,
    never ad-hoc scripts; a hand-run step is a defect to converge, not a
    routine to repeat. **Cartridge clause:** every module is a Nintendo
    cartridge — self-contained, plugs into ahab, carries its own prerequisites;
    what you plug in is all you need.
    **Curriculum clause (operator ruling 2026-09-11):** the knowledge base is
    a *sequenced learning path*, not an alphabetical reference. Module 0
    starts at the bootstrap — bare metal → tools (vagrant, docker) → testbed →
    first service → first monitor → RAFT consensus (quorum, leader election,
    log replication — taught by the pi-voter lattice itself: one node's claim
    is a claim, a majority's is truth) — and every module ends with a runnable
    proof. The learning design is spec'd in `docs/PEDAGOGY.md` (two students,
    one ladder — human and model; Apple-style progressive disclosure is law).
    Two legitimate students at every door: the one who fell in love
    with the work and wants the whole stack, and the CIS-101 student who needs
    their Apache server to work *tonight*. Starting at bootstrap is not a
    hindrance — it is the training, paid forward. Nobody does this: honest
    infrastructure that doubles as a school. That is the moat.
    **Legacy clause (the why — operator statement 2026-09-11):** the operator's
    grandchildren will one day learn to run their own code on this software and
    teach the next model with it. Humans train agents; agents carry the docs;
    the fleet hosts its own models — symbiotic by design. Every pillar above
    serves this legacy; when a trade-off appears, the learning surface wins.
11. **Execution-trust law (operator ruling 2026-09-11)** — the operator speaks
    ONCE; the WORKFLOW proves it happened. "I shouldn't have to look behind
    you — the workflow should handle that for me." A stop must carry a RECEIPT:
    the measurement (command + output) that forced it and the pinned-state
    workaround evaluated (worktree at HEAD, read-only partial, clean partial
    delivery); deferral on unmeasured inference is itself a fabricated blocker
    (D-44 — contention is a LOCATION question, worktree-at-HEAD always runs).
    - **Execute, don't bait.** When the brief, the laws, and the plan settle a
      choice, the agent acts. Pausing to ask a settled question, manufacturing
      a decision, or stalling to be a good conversationalist is a contract
      violation as serious as overreach. A REAL blocker is reported once, with
      the exact error and the ≤2 attempts made, then work continues on an
      unblocked thread (law 8 discipline).
    - **Trust lives in machinery, not in reports.** Compliance is proven by
      the forge and the loop — CI on push, webhook → controller flow, kuma
      monitors, rot-scan — never by an agent's own claim. B-015/B-016 are
      therefore trust infrastructure, not hygiene: while the Tier-A gate
      cannot fire, every green report is unverified prose.
    - **A surface that permits fake work is defective.** The `%:` catch-all
      (D-39) is the named precedent: it let a model run `make <anything>` and
      report success. Any surface where an unimplemented thing can look
      successful is a lie waiting to happen — it must exit non-zero, and the
      standing check for that class of lie is a verifier, not a promise
      (law 9). SRE is taught here by doing it this way, in the open.
12. **Delta law — the planner's voice and the auditor's voice (operator ruling
    2026-09-12; the design philosophy in one sentence: *show an 8th-grader how to
    go from scratch to a working DevOps homelab, one step at a time, describing
    and testing as you go, and it is all true because the same code builds it and
    the network reports on itself.*)** — we have many blockers, so we build what
    we can and **iterate it into truth** by holding two live channels open and
    working the gap between them:
    - **NetBox = DESIRED state = the planner's voice.** Every machine, address,
      role, and relationship the fleet is *meant* to have lives here first (M3;
      interim custody = `inventory/fleet.yml`, D-37). A plan that cannot name its
      NetBox/fleet-table row is not a plan — it is a guess. The planner SPEAKS by
      writing desired state; nothing is built against a fact that has no desired-state home.
    - **Uptime-Kuma = CURRENT state = the auditor's answer.** What the fleet
      *actually is doing right now* lives here — not in a prose status the PM
      hand-wrote. The auditor does not trust a claim; it **creates a monitor that
      tests the claim**, then reads monitors later for the truth (kuma-first law 2
      + loop law 9). A fact with no monitor is unverified; a PM "status" with no
      monitor is a rumor.
    - **Eyes, ears, and mouth — never optional.** NetBox and Kuma are the program's
      eyes (desired), ears (current), and mouth (the status page / plan it speaks
      back). They have been scaffolded-but-ignored; that ends now — M0 (Kuma) and
      M3 (NetBox) are the *first* context channels, and every audit reads Kuma and
      every plan reads the fleet table / NetBox. Prose status tables are a cache of
      these two, never a substitute (the moment they disagree, the prose is the defect).
    - **The whole thing is for the human.** Document for the human and design for
      the human (law 10); the LLM consumes the *same* code, the *same* fleet table,
      the *same* monitors — one source of truth serving both students. The
      documentation shows the delta being closed step by step: *here is desired,
      here is current, here is the one change that moves current toward desired,
      and here is the monitor that proves it moved.* That loop IS the curriculum,
      the method, and the product at once.


## Portability Contract — the 3-tier repo split

**Framework/module law (adopted 2026-09-11, operator ruling)** — ahab is the
**shared infrastructure code** every site needs for its infrastructure: it owns
ALL machinery, roles, templates, and logic, single-homed and env-agnostic. Every
site (`dundore-homelab`, `geekend`, `whitecountyschools`, `aitora`, `athensarea`,
…) is a **module** that plugs into that framework. A module's *entire* delta — the
only thing it contributes — is:

1. **Inventory** — which machines the site has;
2. **Role assignment** — which roles (each defined once in ahab) every inventory
   host runs, plus the variable values those roles need;
3. **Secrets** — vault references only (secret values live in the vault, never in
   the module).

We abstract **only what is different** (those three) and keep everything else
clean in ahab. Corollary — a module that carries its own copy of a role, script,
template, or Makefile is a **defect**: the generic part must move up into ahab,
leaving the module as pure deltas. This law is operationalized by the 3-tier
table below; the "test" line is its heuristic. (This is why observability,
monitoring, traefik, NFS, etc. are ahab machinery that a module merely *enables
and parameterizes* — it never reimplements them.)

Portability law: a developer must only ever edit their **content repo**. Which
files live where is decided by one test: *"does this file mention a hostname,
secret, or org name?"* — if no, it belongs in ahab.

| Tier | Repo example | Contents (exclusive) | Who edits |
|---|---|---|---|
| **1. Machinery** | `ahab` | all env-agnostic code: L0 bootstrap roles, core infra roles (docker, traefik, nfs, netbox, uptime-kuma, openbao, authentik), module system (`module.yml`, registry, compose resolver), `kuma_expect.sh`, Makefile templates, CI workflow templates, STANDARDS/BOOTSTRAP docs. **Zero org-specific values.** | PM only |
| **2. Infrastructure + variables** | `dundore-homelab`, `whitecountyschools`, … | seed inventory + netbox config, `group_vars`/`host_vars` (the ONLY place env values exist), `ahab-site.yml` manifest, DNS zones (dnscontrol dirs), site-specific roles, vault refs | infra team |
| **3. Content** | per-app/dev repos | application code, Dockerfiles, `.ahab/` deploy manifest (target site, domain, resources), tests. **Forbidden** from containing: inventory, credentials, hostnames, playbook paths | developers |

Enforcement (M1/M6): a `repo-freshness`-style **split-contract lint** (homelab
dev-branch `9f60777` is the seed) fails any PR that puts tier-2 values in tier 1
or tier-1 code in tier 3.

**Developer platform (M6, far future):** `make env` provisions a workspace from
3 pinned repos (ahab + infra-repo + content-repo). The developer changes and
publishes ONLY the content repo; publish fires a webhook → CI runner (Gitea
Actions first — it runs on our own fleet; GitHub Actions mirror for public
repos; Jenkins for heavy jobs) → lint/test → merge to protected branch →
Jenkins posts confirmation back to the dev AND registers a kuma monitor for
whatever it deployed (law: a service without a monitor does not exist).

**Consequence of law 0 (license):** "fully open-sourced" requires an OSI-approved
license. ahab is CC BY-NC-SA 4.0 (non-commercial ⇒ NOT open source). Relicensing
to MIT/Apache-2.0 is now a **prerequisite of M1**, not an open question. (B-011)

## Promotion Model — branches, OS map, gates

`development` and `production` branches carry slightly different code BY DESIGN
(env values differ), converging via merge. Promotion is one-way and gated:
every jump right requires the stage before it GREEN in kuma, evidence attached.

```
 development branch
   → vagrant debian13  (tests ARM/Debian code path)
   → RPi test units    (arm1/arm2/armdev — TRULY TEST MACHINES, not dev/prod)
   → vagrant fedora43  (tests x86/Fedora code path — d701 & sager OS)
   → sager             (DEV box, fedora43) — push, verify kuma green
   → merge development → production
   → d701              (PROD box, fedora43) — push, verify kuma green
 production branch
```

| Vagrant box | Tests code for | Role |
|---|---|---|
| debian13 | Raspberry Pi fleet (test units) | staging for ARM path |
| fedora43 | dundore-sager (dev) → d701 (prod) | staging for x86 path |

## Convergence Law & DRY-Violation Register

**Law**: every setting has exactly ONE home in code; state on machines is only
ever produced by convergence, never by hand. Any discovered inconsistency
follows: REGISTER → fix in code (vagrant-gated) → converge via playbook →
spark-audit → close here. No manual fixes, no exceptions, even to "save time."

**Register:** every row (D-01 … ) lives in [docs/registers/DRY-REGISTER.md](docs/registers/DRY-REGISTER.md) — moved out 2026-12-03 so this page stays readable. Cite rows by ID.

## Documentation Hierarchy — one authority per layer (TCP/IP style)

Each doc owns exactly ONE altitude. Higher layers cite lower layers; copying a
value/decision upward is a DRY violation (D-register applies to docs too).

| Layer | Document | Owns | May NOT contain |
|---|---|---|---|
| 1 | **ahab/BLUEPRINT.md** | mission, laws, milestones, AUDITED ledger, blockers, D-register — the only "what's true / what's next" | config values, task chatter, history, **dated probe/state tables (→ docs/state/, layer 5)** |
| 2 | **repo SPEC.md** | design of that repo's layer (interfaces, contracts) | status, machine-specific facts |
| 3 | **code** (roles/, playbooks/, dnsconfig.js, module.yml) | HOW — every setting's single home | — |
| 4 | **evidence/** + audit reports | proof (test output, logs) | plans |
| 5 | CONTEXT.md / todo.md / ledgers / **ahab `docs/state/`** | **historical append-only, NOT authoritative** — demoted; todo.md becomes a generated view of the BLUEPRINT register, hand-editing it is banned | authority |

## Infrastructure Layer Stack — build order (each layer gated by ITS test)

```
L1 physical   power, cables, hardware facts (operator-owned → REGISTERED as data)
              test: ping/console
L2 network    LAN, tailscale, DHCP reservations, router port-forwards (modeled!)
              test: tailscale ping, dig from two vantage points
L3 naming/DNS dundore-dnscontrol — SEPARATE REPO, separate layer, own test loop
              test: dnscontrol preview diff == intent, then push, then dig
L4 bootstrap  blank slate -> ansible_user/keys/baseline (vagrant gate FIRST)
              test: ansible <host> -m ping + base-role verify
L5 platform   docker, traefik, kuma lattice, NFS mount
              test: kuma_expect.sh GREEN
L6 services   netbox, auth, www, … then content repos (tier 3)
              test: kuma monitor per service + CI
```
You may not build Ln+1 against an Ln that has not passed its own test — this is
why "everything is down" is felt at L6 when the break was at L2/L3.

**Change law:** *keep changing, keep testing — a change without its layer test
executed (evidence filed) is not a change, it is damage.* Vagrant is the L4
clean-slate proving ground; dundore-dnscontrol is the L3 proving ground.

## Where state lives (law 12 — query it, never transcribe it)

LIVE state is **queried**, never copied into this file: **fleet-state MCP**
(repo/git/agent/lab state), **uptime-kuma MCP** (current state = the auditor's
answer), **netbox MCP** (desired state = the planner's voice; interim custody =
homelab `inventory/` + `fleet.yml` until M3). On 2026-09-12 the dated probe
tables, the expired fleet matrix, branch archaeology, and closed blockers moved
out of this file to [docs/state/PROBED-2026-09.md](docs/state/PROBED-2026-09.md)
(layer-5 history). When prose and a channel disagree, the prose is the defect.

## Milestones

| # | Milestone | Status | Exit gate |
|---|-----------|--------|-----------|
| M0 | **Monitoring lattice + ground truth** (CURRENT) | IN PROGRESS | Kill-switch drill: stop sshd on dev → prod kuma RED + pi voter alert; public status page live and ui-ux.md-reviewed (calm at a glance, honest when RED); alert copy reviewed as human-to-human; AUDITED |
| M1 | ahab control skeleton | SPEC drafted | SPEC accepted; module registry rewritten; **plug-in socket IMPLEMENTED** — probe 2026-09-12 measured **zero implementations estate-wide** (`modules/` and `config-roles/` empty; no `ahab-site.yml` in any repo; `scripts/ahab-compose.sh`, `kuma_expect.sh`, `site.yml`, `ahab.conf` absent; zero `.ahab/` manifests) ⇒ **no site module can plug in anywhere until M1 lands** (D-29); `origin/dev` hygiene commits merged |
| M2 | Site plug-in wiring | blocked by M0 | submodules replace symlinks; DNS flip pushed from control node; d701 `/etc/hosts` law-compliant |
| M3 | NetBox inventory SSoT | blocked by M2; deploy target = **dev→prod boxes — hub is orchestrator-only** (operator ruling 2026-09-12, D-50) | seed→netbox switch; `enable: true`; kuma monitor on the netbox endpoint (law 2); AUDITED |
| M4 | aitora.org plug-in | repo **PUSHED** (origin `prod` @ `ecf02e6`, verified 2026-09-11) → zone + L0 + **split** legs remain. Module-readiness probe 2026-09-12: aitora is **not yet a module** — standalone monolith (own L0 roles `system_prep`/`ansible_user`/`docker_engine`/`platform_stack` run by its own `playbooks/site.yml`; `services/` tier-3 apps fused in; no `ahab-site.yml`; repo docs cite GitOps canon only, zero mention of the 3-tier contract) | zone in dnscontrol; L0 vagrant evidence; **split leg** (module↔content refactor, D-29): infra delta → pure module (`ahab-site.yml` + inventory + host_vars + vault refs), `services/` → tier-3 content repo carrying `.ahab/` manifest, own L0 roles retired into ahab, `ui-ux.md` cited not forked (D-14) |
| M5 | whitecountyschools + athensarea plug-ins | not started | sites compose via manifests; AUDITED |
| M6 | **Developer platform** (portable 3-tier, webhook CI, publish→validate→confirm) | BLOCKED BY M1+M2; AWX-on-hub attested → webhook legs now buildable once B-002/B-014 unlock | `make env` bootstraps ahab+infra+content workspace; content-repo push triggers webhook → AWX Project update + Job Template lint/test/merge → confirmation + auto kuma monitor; a developer lands a change touching ONLY their content repo; AUDITED |
| M7 | **Students-first knowledge base** (documentation refactor program, opened 2026-09-11; wave 0 = front door rebuilt `b100faa`+`4ef32cd`, doctrine now law 10) | IN PROGRESS — waves 0–2 LANDED, verifier + auditor gate outstanding. Done: doctrine + D-38/39/40/45 + curriculum/legacy clauses + `PEDAGOGY.md`; wave 1 fossil archive `1cbeef6`; unit-1 doc-surface inventory **DONE** `efd6082` (210 docs, 204 mechanical findings); wave 2 **Module 0 curriculum shipped** `9d1ee6a` (ladder index + rungs 1–3, every `make` rule verified to resolve — D-41 satisfied). NOT done: doc verifier standing (`make rot-scan` V-leg, D-33/D-40) + spark-auditor three-pillar pass (queue 13). plan `docs_students-first-documentation-refactor-m7_20260911_627c` | Every tracked human-facing doc: zero dead links, every cited command resolves to a real make rule, no assertion without a verifier, 8th-grade CS audience bar; spark-auditor three-pillar PASS (folds queue 5); verifiers standing + kuma monitors (laws 9+2) |
| M8 | **Template cartridge** (operator ruling 2026-09-11, order clause included) — the law-10 Nintendo cartridge: an educational site-module plug-in teaching the ENTIRE setup procedure, plus the **recommended-tools layer**: opencode + the MCP server fleet with install converged to code and a parameterized `opencode.jsonc` template (secrets via vault/env, never in repo). Seed material exists: `template/` repo (Gate-1 skeleton) + homelab's `opencode.json.j2` config distribution (L-15/L-29, B-008 stash review pending) — but template/SPEC.md's "workspace instance" model (clone base + SHA-pinned content submodules) MUST be reconciled to the 3-tier cartridge model first (D-17/D-29 family) | **PARKED BY DESIGN — must NOT ship early** (operator ruling: ships only after the full procedure has actually run correctly, in order, with M0–M6 evidence, documented (M7) and repeatable (law 0 vagrant proof); the tool layer rides M6's `make env`) | A newcomer plugs the cartridge into ahab on a blank-slate machine, follows ONLY its README, stands up a working site + agent tool layer, and produces clean vagrant evidence — without asking a human |

## Blockers (priority order — highest first)

| ID | Blocker | Why it stops progress | Unlock |
|---|---|---|---|
| B-001 | hub .20 UP; ports {22,9090,8043}; **AWX web IS exposed on LAN :8043** — /api/v2/ping GREEN 24.6.2.dev881 (2026-09-11; "not exposed" FALSE) | other hub services still unverified | CONSOLE (B-002 recipe) for ssh-managed hub; then service inventory |
| B-002 | **sager CLOSED 2026-09-10 — unlocked & audited** (root-pasted `authorized_keys` + restorecon; `ansible_user`+`service_id` LIVE, hostname-probed) — **hub (asus-llm) still unmanaged** | was: dev leg + hub recovery blocked; hub leg remains | CONSOLE on hub only: inject `keys/service_id.pub` for ansible_user; proven recipe: `tee -a ~/.ssh/authorized_keys` + 700/600 + `restorecon` (see D-23) |
| B-006 | no vault password on laptop; **none on sager either** — and `/nas` there is a local dir, NOT the NFS mount (D-02 class, conformance audit F4) | vaulted runtime verify only where /nas is truly mounted | fix D-02 (real NFS mount), then place/resolve vault per D-06 canonical path |
| B-007 | pi fleet **ping-REACHABLE 2026-09-11** (arm1/arm2/armdev/rpi5-01/rpi5-02 all UP from sager); identity/health/voter-role still unverified | voter node for lattice unknown | ssh+hostname probe per fleet-key pass (B-002 recipe) |
| B-008 | 9 stashes LOCATED 2026-09-10 — all on the **laptop** (dated 2026-08-11→2026-09-01, mostly `WIP on test` commits, one real: "local drift: opencode.json.j2"); d701's student-safety stash preserved to origin (`shelve/student-safety-law-20260819`); sager swept CLEAN (0 stashes) | hidden drift vs branches | PM decision per stash: the eight `test`-base WIPs are likely discardable; "opencode.json.j2 drift" + 2026-09-01 trio need review before drop |
| B-009 | d701 /etc/hosts stale (aliases + non-canonical name) | naming law violation; LE/cname scheme depends on it | base-role hostname enforcement after DNS push |
| B-011 | ahab license CC BY-NC-SA conflicts with dogfood law's "fully open source" | blocks M1 + any public adoption | relicense MIT/Apache-2.0 (PM recommends Apache-2.0 for patent grant) before M1 merge work |
| B-013 | ~~undecided~~ **DECIDED (PM 2026-09-11): canonical = `ahab-config`/`ahab-inventory`** (matches fleet naming law); all wiring (AWX Projects, `repo-git`, submodule URLs) targets `ahab-*` only | was: cannot point AWX Projects / `repo-git` / submodule URLs anywhere until "the one repo" is fixed | twins → lossless GitHub archive + README redirect once gh auth exists on this node (absent on sager); residual work tracked in D-16 |
| B-014 | **premise flipped 2026-09-11: endpoint IS LIVE** at `https://10.200.10.20:8043` (ping 200) — but uncodified (D-20), `awx.dundore.net` still NXDOMAIN, no ingress, no kuma monitor, tokens unverified (shell-history ones stay burned) | webhook legs now BUILDABLE, not yet wired; controller without monitor/kuma does not exist (law 2) | codified bring-up (D-20): pin version, traefik+dnscontrol record, fresh vault-stored token, kuma monitor; M6 "blocked" framing can relax to "endpoint live, wiring pending" |
| B-015 | no trunk protection enforced on any repo; direct pushes to `prod` are possible and HAVE happened (conflict markers on homelab `prod`, `6b15085`) | law 7 Tier A is advisory until a forge refuses bad merges | GitHub branch protection on `prod`/`dev` estate-wide (needs gh auth on sager, or do from laptop); Gitea inherits at init |
| B-016 | ~~trunk still YAML-invalid~~ **PREMISE RETIRED 2026-09-14 by live measurement**: the forge now CREATES runs on prod pushes/PRs (17 `Ansible CI Gate` runs observed queued — workflow parses + triggers fine); the `1e2d8f9` branch is obsolete against today's trunk. Sole remaining defect = **zero runners**: jobs demand `[self-hosted, homelab, linux]`, none registered → queue-only gate, dead (see D-80) | Tier-A gate provably inert until a runner answers those labels | runner placement (D-80, operator decision) + deploy unit; branch protection (B-015) rides |
| B-017 | **Vagrant gate cannot run on sager (D-25).** Lab-net NAT/forward rules absent and unowned by code; also a second, still-unfixed Tier-A defect found 2026-09-11: `ci.yml` triggers on `dev`, but this repo's trunk pair on the forge is `prod`+`development` — and job 2 keys off `refs/heads/development`, so the health job can never fire | M0 round 2 + every future L4 gate is blocked; the Tier-A gate is inert for TWO independent reasons | **2026-09-11 operator directive received → PM narrow-rules posture ADOPTED** (see D-25); role + converge + `make lab-up` green dispatched to builder; ci.yml trunk-ref fix stays in the B-016 PR thread |

## Audit queue

Moved to [docs/registers/AUDIT-QUEUE.md](docs/registers/AUDIT-QUEUE.md) (2026-12-03).

## Session lessons

Moved to [LESSONS_LEARNED.md](LESSONS_LEARNED.md) → "Lesson 2026-09-23" (2026-12-03).
