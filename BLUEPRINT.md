# BLUEPRINT — Program Master Record

**For humans in one paragraph:** this is the program's master ledger — what AHAB
(Automated Host Administration & Build) is trying to become, what is actually true
today with evidence, what is drifting (`D-##` rows), and what is blocked (`B-###`
rows). You don't read it end to end: use the navigation index below, jump to the
section that answers your question, and look up register rows by id with grep.
Day-to-day routing lives in [README.md](README.md); this file is where claims come
to be proven or die.

**This file is the single source of truth for direction, milestones, audited
state, and blockers.** If it is not written here with evidence, it is not true.

**Path legend:** paths in register rows are relative to the repo the row names —
estate repos cited include `ahab`, `dundore-homelab`, `dundore-dnscontrol`,
`aitora`, `geekend`, `template`, `ahab-secrets`, and `banking_app`. Several exist
only on the control node, not beside this checkout; a path that does not resolve
here is a cross-repo citation, not a dead link. Rows are frozen records — their
paths are what was true at their date.
Updated by the project manager; only **spark-auditor** may set status `AUDITED`.
Statuses: `UNVERIFIED` → `LIVE-PROBED` (PM, evidence linked) → `AUDITED` (spark-auditor PASS).
Plan tool id: `feature_ahab-control-repo-foundation_20260909_b993` (execution detail only).

## Navigation index — jump, don't load

Size band per section: `light` < 2 KB · `med` < 10 KB · `heavy` < 40 KB · `huge` ≥ 40 KB.
Bands, not counts, so they do not rot.

| Section | Answers | Size |
|---|---|---|
| Truth Hierarchy | Which channel wins when a doc and reality disagree | light |
| Mission & Composition Law | What ahab is, and what may live only in a site repo | heavy |
| Portability Contract — the 3-tier repo split | Which repo tier owns a given file | med |
| Promotion Model — branches, OS map, gates | How a change moves dev → prod, and what must pass first | light |
| Convergence Law & DRY-Violation Register | Every known drift row `D-##` and its status — the debt ledger | huge |
| Documentation Hierarchy | Which document owns this fact (one question, one home) | light |
| Infrastructure Layer Stack | Which layer's test must pass before the next is built | light |
| Where state lives | Where to query live state instead of trusting prose | light |
| Milestones | Where the program is (M0–M8) and each exit gate | med |
| Blockers | What stops progress now, `B-###`, highest first | med |
| Audit queue | What spark-auditor runs next | heavy |
| Session lessons — LE-on-prod 2026-09-23 | What the last session learned (append-only history) | med |

The register and the audit queue are most of this file: look a row up by id
(`grep -n 'D-55' BLUEPRINT.md`) rather than reading them end to end.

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
   - **Automated deployment (operator ruling 2026-12-02 — AWX RETIRED):** the
     failing middleman is removed from the architecture; AWX is no longer the
     GitOps controller and will never be codified (the B-014/D-20/D-53 register
     rows stay frozen as the history of why). The controller is a **lightweight
     LLM orchestrator on d701 (prod, 10.200.10.10; `d701.dundore.net` is an
     alias of `prod.dundore.net`)**: the **pi.dev harness with its agents**
     (configuration = `~/.pi` on the orchestrator host, itself a git repo)
     invoking **`ansible-runner` / the `ansible-playbook` CLI** as a controlled
     subprocess. The delta loop (law 12) is now the wiring diagram itself:
     **NetBox (desired state)** feeds inventory live through the
     `netbox.netbox.nb_inventory` dynamic-inventory plugin against
     `https://netbox.dundore.net` (token via `NETBOX_TOKEN` env,
     `config_context: true`, grouped by device_roles/sites/tags);
     **Uptime-Kuma (actual state)** fires webhooks at the orchestrator; the
     orchestrator closes the desired→current gap by running a playbook.
     Execution contract:
     (a) **repo scope** — exactly THREE parent-level GitHub repos are cloned
     and pulled on d701: `ahab`, `dundore-homelab`, `dundore-dnscontrol`
     (these and only these), `git pull --ff-only` in each before every run so
     a run always uses the latest trunk commit;
     (b) **allowlist tool** — the agent-facing run tool accepts ONLY a
     `playbook_name` from an explicit allowlist, a `--limit` target that
     exists in NetBox, and sanitized `extra_vars` — never a free-form command;
     (c) **AWX-feature replacements** — credentials: Ansible Vault decrypted at
     runtime via `--vault-password-file` (values canonical in OpenBao, vault
     password at the D-06 path); job logs/history: ansible-runner's structured
     per-run artifacts (stdout, status, rc) or `log_path` in ansible.cfg;
     concurrency: `flock` per host so two webhooks never run overlapping
     playbooks on the same box.
     The 2026-09-12 D-20 ruling STANDS — the control plane is recreated from
     code, and it is now small enough that it can be. The L3 DNS law also
     stands: no automation ever runs the registrar `push`; the orchestrator may
     run `preview`/`check` only. Host-side convergence keeps the `repo-git`
     ansible-pull primitive + `repo_freshness`. Hosts update themselves from
     Git; nobody hand-pushes.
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
license. ahab is **Apache-2.0** (OSI open source, explicit patent grant) — operator
decision **2026-10-09**. Relicensing off the earlier non-commercial license was a
**prerequisite of M1**, not an open question, and is now **satisfied**. (B-011 — resolved)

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

| ID | Drift (one truth → the copies) | Code fix | Status |
|---|---|---|---|
| D-01 | Vault pass: `~/.config/ansible` vs `repo/secrets/.vault_pass` vs `/nas/secrets/ansible` | resolver in setup-control-node.yml (done, ungated); NAS mount real on all boxes (D-02) | CODE PARTIAL |
| D-02 | `/nas` on d701 is a LOCAL DIR, not the NFS share from storage.dundore.net — "same path, two trees, one stale" (audit 2026-08-21); **2026-09-11: same class on sager**; **root cause 2026-09-11: sager fstab ALREADY carries `storage.dundore.net:/volume1/nas /nas nfs _netdev` — the boot mount silently fails (storage dead, D-13) and the local tree silently shadows it**; **operator ruling 2026-09-11: |  | TODO (role write gated on D-25 unblock; real-target convergence gated on D-13) |
|  | /nas is a CORE DEPENDENCY — Ansible-owned, converged, asserted — never a manual step** | nfs role mounts storage.dundore.net on every fleet node; assert mountpoint fstype=nfs4; **fail LOUDLY when `/nas` exists but is not the mount while holding files (shadow-dir detection); reconcile local tree before first real mount — never silently bury it**; prove the role in-lab with a mock NFS server (storage down is not a gate exemption) | |
| D-03 | storage (ASRock NFS server) absent from ansible inventory entirely (L-17); mgmt port unknown to us; **operator fact 2026-09-11: storage gates NFS by client IP — export allow/deny per client — so EVERY machine we deploy to must be registered on storage.dundore.net or its /nas mount fails by design**; registration must become an inventory-derived deploy step, not folklore |  | TODO (needs console/operator facts; re-probe 2026-09-11 from sager: ping DEAD, {2049,111,445,80} closed — D-13 stands) |
|  |  | add to inventory once reachable; nfs role owns exports config **from inventory (client allowlist generated from fleet hosts)**; "register client IP on storage" documented as machine-onboarding step | |
| D-04 | DNS: `ap` and `storage` both A→10.200.10.35 (documented conflict) | resolve actual IPs → single A + CNAME per naming law | TODO |
| D-05 | /etc/hosts aliases on d701 (manual fossils); naming law = 1 name/IP | base-role replace+purge tasks (written today; vagrant gate pending) | CODE DONE, GATE PENDING |
| D-06 | ~~two vault variants~~ CONFIRMED same secret (operator 2026-09-09); canonical = /nas/secrets/ansible/vault_pass | resolver merged (37d6a90); move file to /nas when L5 NFS lands (D-02) | CODE DONE, WAIT L5 |
| D-07 | ansible.cfg machine-specific paths (vault fixed today; check rest per repo) | portability lint in CI: reject absolute personal paths in repo configs | CODE PARTIAL |
| D-08 | Prod kuma monitors itself; no off-box alert | monitoring_bootstrap lattice (M0) | IN PROGRESS |
| D-09 | **DECIDED (operator 2026-09-09): (a) LAN+tailnet-only.** No public exposure; no DDNS/public A. Sites resolve/serve from LAN + tailnet only | follow-up registered as row D-09a (was forward-ref only until conformance audit 2026-09-11) | CLOSED→D-09a |
| D-09a | tailnet split-DNS: dundore.net must resolve on tailnet (registered 2026-09-11; cited by D-09 close with no row before) | operator console action; kuma probes both vantages once in place | AWAIT OPERATOR |
| D-10 | www homepage (tier content inside homelab) hardcodes legacy hostnames (`dundore-sager:5006`) | rewrite www links to canonical names; storage link (:8080) also depends on D-04 conflict being resolved | TODO |
| D-11 | flame exposed raw on d701:5005 (docker-proxy), bypasses traefik | flame labels → traefik router flame.dundore.net, drop published port | TODO |
| D-12 | **traefik broken end-to-end**: live /etc/traefik/traefik.yml has NO code home (repo template lacks dnsChallenge block — pure config drift); docker provider watch timeout (5-min cycle) → zero TLS routers → TRAEFIK DEFAULT CERT everywhere; namecheap LE env incomplete (no NAMECHEAP_API_TOKEN/REMOTEHOST); `api.insecure=true` dashboard on :8080; stale 53KB acme.json predates box swap |  | CODE TO WRITE (after L4 gate) |
|  |  | traefik module owns static config TEMPLATE (env from vault, token added, insecure dashboard off, provider watch fixed); converge + kuma monitors + openssl probe per cert | |
| D-13 | storage ASRock: no answer on .35 {80,5000,5005,8080} from inside LAN (2026-09-09); box down or IP stale | operator: power/console status → enters inventory as L1 fact | AWAIT OPERATOR |
| D-14 | `ui-ux.md` fleet-binding (hospitality law) yet forked per repo. **WHOLE-ESTATE DUPLICATION MEASURED 2026-09-13** (md5 sweep, tracked+untracked, 5 repos): the only byte-identical cross-repo class was `ui-ux.md` ×4 (`60a05c36…`); the dominant class is same-contract filenames forked with no drift verifier — Vagrantfile ×4 (→D-57/D-15), Makefile ×3 (→D-18), ansible.cfg ×3 (→D-07), ci.yml ×2 (→B-016), |  | |
|  | CONTEXT/SPEC/README (doc-hierarchy law). Side-finding: ahab tracked a 0-byte phantom `docs/BRANDING_STANDARDS.md` (D-18 family; gone in later prod state — re-probe before citing) |  | |
|  |  | dedup mechanism per file (PM ruling 2026-09-13): cite-pointer = default; submodule = fresh-clone-physical requirement (Symlink law); ahab template + module values file = D-57 shape; pinned vendored copy = M8 cartridge only, equality-verified. Standing check (unclaimed, rides rot-scan): no tier-1 doc body in any module, only ≤20-line pointers | |
|  |  |  | **ui-ux CLASS AUDITED 2026-09-13** — operator push-authorized; sequential wave landed 5/5 (ahab canon first, zero dangling window): canon `ahab/docs/UI-UX.md` byte-identical `60a05c36…` @ `5a6e992`; uniform 14-line pointers `d9331396…` (homelab `64b7841`, aitora `4a8c7a9`, template `aaaf1b2`, geekend `1faadcc`); estate-wide orphan-body scan = exactly 1 hit; canonical curls 200/200 → spark-auditor |
|  |  |  | 7/7 PASS `dundore-homelab/tests/evidence/uiux-pointerize-audit-2026-09-13.md` @ `95a1322`. Measurement-row twin on `feature/m1-plug-in-socket` `2816cdb` — at that merge take prod's row. Sibling classes stay open in their rows; this row's mechanism ruling is their fix contract |
| D-15 | Vagrantfile forked by machine: `development` = libvirt-only (`c2e7940`, was unpushed on d701's copy) vs `production` = VirtualBox + F-5 fossil-plant gate (`cf713ba`) — same file, merge collision certain at next cross-branch merge | provider-per-host (host fact/env selects provider) or split stage-0 files; reconcile at next cross-branch merge | TODO |
| D-16 | Repo estate is a **superset, not a fork**: `ansible-config`/`ansible-inventory` are byte-identical renames of `ahab-config`/`ahab-inventory` (same tree hash) — two names, one truth, drift guaranteed | declare ONE canonical name per repo (recommend the `ahab-*` pair, matching the fleet naming law); archive/redirect the `ansible-*` twins after git-history reconciliation so nothing is lost; `repo-git`/`bootstrap.sh` point only at canonical | TODO (B-013 unlock) |
| D-17 | `ahab-module-docker` is a stale copy of `ahab-module-common` (identical except a config-lookup refactor); it ships **no** docker role. `ahab-modules` holds only `apache/` + committed `INITIALIZE.md`. `MODULE_REGISTRY.yml` names 8 non-existent `ahab-module-*` repos | module registry is the SSoT; delete phantom entries; retire per-module-repo fiction — directory-based modules live **inside ahab** (`modules/<name>/module.yml`, SPEC §3); consolidate common module into ahab, single `docker` module for real | |
|  |  |  | TODO (M1) |
| D-18 | Committed build cruft everywhere: 9 Makefile variants (`backup-broken`, `bak2`, `original`, `refactored-example`, `~HEAD`…), `Makefile~HEAD` in ahab-inventory, `INITIALIZE.md` in ahab-modules, 3 duplicate Makefiles symlinked across repos by bootstrap.sh | `make` targets are the single build entrypoint; remove all `Makefile.*` backups (they live in git history now — trust but verify: git has them); replace cross-repo Makefile duplication with one file + submodules, not symlinks | TODO |
| D-19 | `ahab-secrets/scripts/setup-secrets.sh` embeds **realistic plaintext passwords** for dev AND prod (Aruba/Ruckus/SNMP) — violates GitOps-law secret clause | generator must emit `ansible-vault`-encrypted output or `openssl rand`-generated `REPLACE_ME` tokens; no plausible literal in any example, ever; spark-audit the whole secrets tree | TODO (B-014 unlock) |
| D-20 | **hub AWX lives in shell-history, not code — observed state, explicitly NOT intended state (attribution corrected 2026-09-12).** Evidence is physical, not testimony: live version string `24.6.2.dev881+gf1a3e13df.d20260730` = dev/dirty/unpinned `ansible/awx` `devel` checkout (probed 2026-09-11/12, heartbeat fresh); OAuth tokens created via `awx-manage` passed through shell history → permanently |  | |
|  | revoked; `awx.dundore.net` ingress + DNS vanished (dig empty 2026-09-10); UI hand-built (`make ui`, `docker cp`, `collectstatic` ×15 retry loops). **Operator ruling 2026-09-12: "I never said that. as a matter of fact I want everything as code. everything possible." + standing directive: "recreating these roles - awx, jenkins, gitea, the workflow, the whole setup - from code. over and over and |  | |
|  | repeatedly exactly the same. I'm giving you the tools" — shell-history is evidence of the disease, not provenance to preserve; the hub is not exempt because it is the orchestrator (D-50)** |  | TODO (B-002 console key-inject = the one physical step; code/playbook legs authorable NOW, vagrant-gated per law; operator tools for exactly this exist: the live AWX controller, the fleet, the monitors — use them) |
|  |  | full control-plane codification: (a) AWX: version-pinned checkout, compose env rendered from vault, idempotent migrate→superuser→token (fresh vaulted token; old ones stay revoked), UI from release assets not dev builds; (b) ingress via traefik + dnscontrol row (`awx` CNAME→hub — D-50(b)); (c) kuma monitor (law 2); (d) Jenkins, Gitea (never initialized — initialize it in code; canon: Gitea = forge | |
|  |  | of record), GitHub runners, and the webhook→controller flow enter the same code-home; (e) **reproducibility gate (trust law, "reproducibility as oracle"): the whole hub setup rebuilds from Git alone on a clean slate — twice, diff-zero — vagrant-gated (D-46)**; the live fossil gets REPLACED, not repaired (converge after B-002 key inject) | |
| D-21 | DNS zone naming-law debt (audit 2026-09-11): service/alias **A** records (`uptime*`, `gitea`, `dev-gitea`, `traefik`, `authentik`, `flame`, `banking`, `rpi5-01-gitea`) and machine-alias A-twins (`hub`≡`asus-llm`, `arm1`≡`rpi5-01`, `arm2`≡`rpi5-02`) — ≥2 A per those machines, violates "one A per machine, rest CNAME" | dnscontrol rewrite pass: one A per machine + CNAMEs for every alias/service name; gate = `dnscontrol preview` diff == intent, then push, then dig (L3 loop) | TODO |
| D-22 | `host_vars/d701.yml` sets `uptime_kuma_domain: uptime.dundore.net` but `uptime` → **dev** (.15) in code+live — prod's kuma domain var targets the DEV box; breaks M0 "prod checks dev / dev checks prod" leg | prod kuma endpoint must get its own distinct name/IP (real prod kuma location still UNVERIFIED — B-002 hub/CONSOLE or profile-A check on d701); fix host_vars + monitor leg after that fact | TODO (needs d701 profile-A probe) |
| D-23 | SELinux unaccounted in Ansible: file-level tasks (`copy`/`template`/shell-pastes) on enforcing Fedora leave wrong contexts — the failure is silent (no "bad ownership" line in `/var/log/secure`, just `preauth` close); sager's lockout twin (0-byte `authorized_keys` + near-miss labeling) is this exact class | selinux-aware modules (`ansible.posix.authorized_key`, `file`+`sefcontext`) or explicit `restorecon` on every managed path; context asserts in verify tasks | TODO (operator-raised 2026-09-10) |
| D-24 | **DOWNGRADED 2026-09-11 (L3 container probe): the registrar edit never happened.** `dnscontrol preview` = **0 corrections** and authoritative NS (`@dns1.registrar-servers.com`) answers `gitea A 10.200.10.15` == code; SOA serial `1789082342` = the `711a389` push window, so no post-push edit is possible. The CNAME our conformance audit saw was a **stale intermediate-recursive answer past its 300s |  | RECLASSIFIED (auditor confirm pending); method addendum 2026-09-12 |
|  | TTL** (audit dig never hit the authoritative NS; prime suspect sager's dead forwarder .10 — see D-25/D-08 class). Conformance-audit F1 is reclassified as a vantage/cache artifact; pending spark-auditor confirmation |  | |
|  |  | nothing to reconcile in the zone; fix the *method* instead (audits dig authoritative NS, never a caching resolver) + keep D-21 service-name debt; D-21 stands. **ADDENDUM 2026-09-12: even `@dns1.registrar-servers.com` varies** — a lone phantom `awx A→.20` authoritative answer was measured while the SOA serial stayed `1789082342` (== no zone write; rounds 2–3 + full record set agreed zone==code). | |
|  |  | Method: an anomalous authoritative answer needs a second agreeing round before it becomes a zone FACT (registered while filing D-50) | |
| D-26 | **www homepage (`dundore-homelab/www`) — the hospitality-law first-contact surface — has never been reviewed.** Findings 2026-09-11: **PII/credential-shaped data committed in index.html** (personal iCloud Numbers banking-spreadsheet URL incl. iCloud token path + `#Penfed_Bills_8026`; dermatology SSO link whose base64 `login_hint` decodes to firm/patient-login context); visitor-facing internal |  | |
|  | leakage (footer: “extracted from flame”, `todo.md W-20` citation = layer-5 in a customer surface); naming-law-violating links (raw IPs `192.168.1.254`, `192.168.1.75`; raw ports `d701:7080`, `storage:8080`; legacy `dundore-sager.dundore.net:5006` = D-10); mixed http:// on an https page; deploy route is NOT GitOps-clean (compose fragment spliced into the live monolith by |  | |
|  | `scripts/deploy-www-homepage.sh` = a drift mechanism) | rewrite links to canonical names (with D-10 pass); move personal/banking links out of the repo file (vault/1Password); footer = human-to-human, zero internal artifacts; spark-auditor ui-ux review = queue 5 MUST include www; replace splice-script route with module-owned template | |
|  |  |  | TODO (filed 2026-09-11 operator prompt; audit queue 5 extended). **RE-CONFIRMED LIVE 2026-09-15** (`index.html:57/60/70/127`, present at HEAD): a cold-start audit reported this row fixed on a zero-hit search whose tool (`rg`) is not installed on the node — claim retracted, row stays open; evidence homelab `tests/evidence/cold-start-8thgrader-2026-09-14/00-AUDIT.md` |
| D-27 | **Two different keys both named `ansible_id.pub`**: repo `keys/ansible_id.pub` (sha `df2c1890…`) ≠ vault `/nas/secrets/ansible/ansible_id.pub` (sha `cc0e1ff9…`); only the vault pair's private half exists on sager; d701 denies all sager identities ⇒ fleet has no single key truth (D-01/D-06/D-23 class — names lie, hashes are truth) |  | TODO (rot-scan v1 carries the check; key convergence role after) |
|  |  | keypair has ONE home (vault = canonical store, repo tracks the matching pubkey copy); rot-scan check (law 9): sha256 equality vault↔repo for every managed pair + authorized_keys presence probe per reachable host — fail loudly | |
| D-25 | **The lab-host NAT prerequisite lives in no code, so the vagrant gate has never run on sager.** Round-2 (2026-09-11) died at `roles/docker` with `urlopen error [Errno 101]` — guest has DHCP + route, gateway pings, guest→WAN fails. nft ruleset: `FORWARD policy drop` with **no virbr0 accept**, masquerade only for docker's 172.17/16 + 172.19/16, **nothing for 192.168.122.0/24**; firewalld (which |  | |
|  | Fedora's libvirt delegates rule-installation to) is **not running**, and libvirt's `default` net is **inactive in `qemu:///session`** — the URI vagrant actually uses (`make lab-reap` proved the orphan ran there). Round-1 evidence (2026-09-09) passed on a *VirtualBox* host, which is why this never bit before → law 0 violation: a blank-slate control node cannot run our own gate |  | |
|  |  | converge the prerequisite from code: FORWARD-accept + MASQUERADE scoped to the lab net, `ip_forward` persisted, and the lab net active in the URI vagrant uses — new role/playbook, vagrant-gated, then `make lab-up` green | |
|  |  |  | **UNBLOCKED 2026-09-11 — operator directive ("no more excuses… real-world testing") adopts PM narrow posture: dedicated nft table scoped to lab net + persisted `ip_forward` + `default` net active in `qemu:///session`; firewalld stays OFF; zero change to existing service exposure. 2026-09-11 re-probe: sudo -n OK; FORWARD policy drop; 7 ruleset lines mention 192.168.122 (builder classifies existing |
|  |  |  | rules first); `default` net inactive @session; ip_forward=1 runtime. Builder dispatched (homelab `roles/lab_host` + converge playbook)**. **POSTURE SUPERSEDED 2026-09-12 → D-46 (operator objection): the runtime-nft mechanism this row adopted is itself the defect — see D-46 correction legs (a)–(g); lab_host code quarantined** |
| D-28 | **Sentry observability — demo projects pruned; machinery not yet built (filed 2026-09-11).** Org `walt-dundore` held 4 demo projects; `opencode`+`python` **soft-pruned** (DSNs deactivated, renamed `RETIRED-demo-*`) — permanent delete unavailable via MCP (no delete-project tool) → operator UI click. Only real code host = `banking_app` (`server.py` opt-in `send_default_pii=False`; `mcp_server.py` |  | |
|  | entrypoint wired to the app's existing `app/telemetry.py` 2026-09-11 — it previously swallowed exceptions unmonitored). `aitora` services (`catalog_api`, `inference`) exist but are **undeployed** (M4, no zone/DSN) |  | |
|  |  | per Framework/module law Sentry is single-homed **ahab machinery**: one env-agnostic init + `SENTRY_DSN` injected from vault by the deploy role + a monitor per service; site modules only enable+parameterize. Machinery build is **vagrant-gated → blocked by D-25/A**. DSN custody: one vault path per service (`/nas/secrets/sentry/<service>.dsn`, 0600), never in repo. banking_app's app-local | |
|  |  | `init_sentry()` is legitimate tier-3 app code, not machinery duplication | TODO (role vagrant-gated on D-25; DSN provisioning at first deploy). **2026-09-14 operator directive — all first-party python instrumented** (unit `sentry-wiring-0914`, 21 files, 7/7 checks + py_compile green; `spark-auditor` queue rides next milestone event): banking_app via its `app/telemetry.py` single home (server/mcp/ingest/gate/backup inherit; PM fixed brief-introduced cron sys.path defect |
|  |  |  | in `tools/backup.py`, import verified); aitora services+swarm tools+seed+spikes; homelab `mcp/{fleet_state,uptime_kuma}/server.py` + `scripts/kuma_monitor.py`; ahab scripts get **env-only DSN** (portability law: DSN names the org — tier-1 zero-value rule). Site-tier init = `SENTRY_DSN` env **or** operator's literal default — directive supersedes "never in repo" for site tier, vault seam preserved |
|  |  |  | via env override; `send_default_pii=True` supersedes banking's PII-off posture (operator ruling same day). **Channel verdict PENDING OPERATOR:** directive DSN == the soft-pruned `python` project's key (this row's own prune record); ingestion measured 403 `{"reason":"ProjectId"}` 13:33–14:30Z → HTTP 2xx from 14:45Z, yet zero events queryable (issues list, discover, direct event-id fetch, both |
|  |  |  | region endpoints) — signature of deactivated/spam-qualified project silently dropping. Operator UI glance: walt-dundore.sentry.io → project `python` → reactivate or name the banner (quota/billing/spam) |
| D-29 | **Tier-1 inversion — the framework lives in the module (refactor-drift sweep 2026-09-11).** ahab `roles/` = apache/mysql/php LAMP-era only; `kuma_expect.sh`, `site.yml`, `ahab.conf` absent (43 tracked files cite the last one); `modules/` + `config-roles/` are uninitialized submodules; duplicate `%:` catch-alls make any typo exit 0 — while dundore-homelab single-homes the L0/L5 machinery every site |  | |
|  | needs (base, bootstrap, fedora-baseline, docker, nfs, traefik, uptime_kuma*, netbox, openbao, authentik, repo-git, state_watch, common, `bin/law-gate.sh`, `scripts/kuma_expect.sh`, `mcp/fleet_state`). Inverted at the other end too: aitora carries tier-1 roles + tier-3 apps fused; banking_app leaks hostnames/playbook paths into tier 3 |  | TODO (M1; evidence `docs/audits/refactor-drift-2026-09-11/` 01 F-AH01/22, 02 F-HL18/25, 04 F-ST03, 05 F-BK01) |
|  |  | M1 **is** this lift: move the org-agnostic inventory (02 §"Tier-lift-up inventory") into ahab, leaving the module as inventory + host_vars + vault refs + `module.yml`; license prerequisite **SATISFIED** (B-011 RESOLVED / DECIDED — operator decision 2026-10-09: Apache-2.0); add the inversion leg to split-contract lint (→ D-33/V3) so a role copy inside a module fails CI | |
| D-30 | **Four convergence entry points, one of them lying (sweep 2026-09-11).** Root `main.yml` (play pinned to hub hostname), root `local.yml` (references roles `flame`/`gitea`/`github-runner` — none exist, so it dies at role resolution), `playbooks/provision.yml`, and the `repo-git` ansible-pull timer template — the last being law 6's real route, which **nothing installs** while |  | TODO (evidence 02 F-HL03/05/06/17) |
|  | `verify-baseline.yml:185-197` ASSERTS the timer exists. Ledger A-08 "pick one and delete the other" never executed. `roles/fedora-baseline` (14 files = the whole x86 OS path) is referenced by zero playbooks | one host-side route (repo-git + provision.yml); other three pruned or moved to named playbooks; **a verifier may assert only what convergence installs**; fedora-baseline gets an entry point or is archived | |
| D-31 | **`context` repo is a live reverse map of the fleet (sweep 2026-09-11).** Its agent-facing `RULES.md`/`PROJECT_OVERVIEW.md` still teach d701=dev / sager=prod — inverted by the ratified flip — and hold a second, stale home for the fleet table (asus-llm "Jenkins & GitHub Runner" vs AWX hub); 50 of 56 tracked files are a verbatim awesome-copilot/gh-aw dump whose 35 workflows target trees this repo |  | TODO (evidence 06 F-CT01–05) |
|  | never had, 6 of them scheduled and write-back-capable; trunk is `production` + live `main`; the keep-both-sides consolidation silently deleted 6 root docs that `RULES.md` still orders agents to read | decide the repo's fate (agent-dump → strip `.github/`; fork → LICENSE/README/upstream); mark RULES/PROJECT_OVERVIEW `SUPERSEDED — historical` so no agent consumes them as truth; drop duplicated fleet tables, link homelab README §1; trunk rename rides Q-05 | |
| D-32 | **Estate secret/PII chain (sweep 2026-09-11).** aitora tracks a live-format bearer token (`opencode.jsonc` — named as debt by its own template doc, never remediated) plus plaintext DSN/password literals in 5 files; `paperless/` holds 3 plaintext env files and inline weak DB passwords in the live compose guarding 70 personal PDFs (458M docs/logs/index, no backup or exclusion policy anywhere) while |  | |
|  | its vault symlink dangles (`/nas/secrets/paperless.secret` missing, `/nas` not a mount); banking_app keeps two real-finance SQLite files in the worktree (gitignored, history verified clean); www homepage PII stays D-26 |  | PARTIAL — Q-10/Q-11 AWAIT OPERATOR; code legs (vault refs, root .gitignore) proceed unblocked (evidence 04 F-ST01/02, 05 F-BK09, 07 F-ES07–10) |
|  |  | rotate/burn the token (**Q-10** — credential custody is the operator's), move every credential to vault/OpenBao per law 6, PII quarantine + backup+exclude policy **before** any estate-hygiene tooling touches the tree (**Q-11**), root `.gitignore` as interim shield while the phantom `.git` lives, relocate the SQLite worktree files | |
| D-33 | **No standing verifier for the three dominant drift classes (sweep 2026-09-11; law 9 gap).** 129 findings reduce chiefly to: references that do not resolve (~20), gates that cannot fire (~8), tier-contract violations (~8) — with no executable check for any of them, each regrows silently the moment the refactor moves code. Proof this is not theoretical: `ci.yml` has been YAML-invalid on trunk since |  | TODO (design filed; builder brief for V1–V3 queued) |
|  | it was written, no check noticed, and pass 1–2 of an audit read it as fixed **by eye** | build rot-scan v1 per `dundore-homelab/docs/audits/refactor-drift-2026-09-11/FEEDBACK-LOOP.md` **V1–V3** (static → NOT blocked by D-25): one `make rot-scan` entrypoint + playbook, a kuma monitor per check (law 2); V4–V8 land as D-02 / forge / lab-gate unlock | |
| D-34 | **Inventory is not the fleet's map (fleet-blueprint probe 2026-09-11).** `storage` — which gates `/nas` for every node — appears in **zero** inventory files (`grep -c storage inventory/hosts` = 0, D-03 confirmed); the DGX Spark cluster that serves this program's own inference is known to ansible only as `gx10-741d`/`gx10-6ca0` with **no DNS record** (`spark1`/`spark-1` empty at the authoritative |  | |
|  | NS) while homelab CONTEXT §2 still asserts a `spark1.dundore.net:8000` endpoint; inventory pins `10.2.8.x` LAN IPs for boxes that are tailnet-only from here (timeout ≠ down); the hub is named bare `asus-llm` in inventory, which does not resolve from sager, so a live machine with a 200 on AWX reads as "unreachable" |  | TODO (sparks naming = L3 loop, unblocked; storage rides D-13; inventory FQDN pass is a code fix, vagrant-gated) |
|  |  | every machine gets ONE canonical name in DNS + the same name in inventory (naming law, FQDN not bare host); sparks named + registered (L3 loop, then `make probe`); storage enters inventory on power-restore (D-13); tailnet-only hosts get `ansible_host` = tailnet IP or a documented jump; CONTEXT §2 endpoint claim re-verified or corrected | |
| D-35 | **The fleet layer-matrix has no standing verifier (law 9 gap).** §Fleet Blueprint above is hand-probed: its truth expires the moment a box moves, and the program has repeatedly mistaken a stale row for a live one (d701 tailnet, dev-kuma-down, sager "unlocked") |  | TODO (builder brief; static legs unblocked, ssh legs behind Q-07) |
|  |  | one entrypoint `make fleet-status` aggregating `make probe` + `make identity` + `make state` + `tailscale status` + authoritative-NS dig into a single timestamped artifact, classified by failure message (identity / DNS / route / key-denied / down) rather than exit code; one kuma monitor per layer column (law 2); the artifact it writes becomes §Fleet Blueprint's evidence link | |
| D-36 | **DNS flip moved names without their serving prerequisite — zone↔router conformance has no verifier (incident 2026-09-11: operator could not reach dev Kuma).** N-09 flip moved `uptime-dev`/`dev-uptime` A records .10→.15 verified by dig (record == intent ✓) — but the dev box's traefik serves only `Host(uptime.dundore.net)`, so names landing on a box with no matching router answer traefik default |  | TODO (builder brief dispatched 2026-09-11) |
|  | **404**; prod still runs the fossil `Host(uptime-dev)` rule (forced-Host probe → .10 = 200, LIVE-PROBED 2026-09-11). Both mismatch halves live; flip evidence claimed "0 corrections" while orphaning 2 names: L3 changed without its L5/L6 counterpart, and no standing check connects a zone name to the router that must serve it (law 9 gap, D-33 class) |  | |
|  |  | (a) router rules serve every zone name targeting their box — dev `kuma_traefik_labels` gains alias Host matches; (b) deploy-time assert in `monitoring_bootstrap`: post-start, probe each declared hostname through traefik, fail on 404 (a container named for its box may not be unroutable); (c) standing verifier `make name-audit`: every active zone name → authoritative dig → HTTPS probe → classify OK | |
|  |  | / 404-missing-router / down / NXDOMAIN, timestamped artifact + kuma monitor (law 2), proven by planted dead name. Zone alias hygiene (A→CNAME) stays D-21, operator-gated push; prod fossil router + `uptime_kuma_domain` stays D-22 (profile-A on .10) | |
| D-37 | **Agents reach for a hostname SSoT that is down — interim custody chain decided, table not yet built (operator prompt 2026-09-11).** The truth-hierarchy ruling seats inventory in NetBox (M3, never deployed), and agents/LLMs keep trying to resolve hosts there (netbox MCP fails by design; `inventory/netbox.yml` carries an aspirational "SSoT: All host data sourced from Netbox" header + `strict: true` |  | |
|  | — dormant today (`--list` exit 0) but enabling it without NetBox deletes the whole inventory). Meanwhile hostname facts are hand-copied across ≥3 homes (`inventory/hosts`, `dnsconfig.js`, tailscale labels) — the same root as D-34/D-21/D-36/D-04. AWX is LIVE on hub and "fills roles NetBox will handle later" — true for its **query/execution** roles, false for its **authoring** role: hand-keyed AWX |  | |
|  | inventory = state outside Git = Convergence-Law violation, D-20's exact fossil class | one canonical fleet table `inventory/fleet.yml` (tier-2): machine records (canonical name/IP/role/site/ssh-route) + service map (name → machine → serving router); generators render `inventory/hosts` + `dnsconfig.js` FROM the table, and every verifier (probe/identity/name-audit/fleet-status) reads it; agent lookup = `make lookup NAME=x` (one sanctioned answer channel). **AWX = GitOps transport + | |
|  |  | query replica: Project SCM-synced from Git, update-on-launch, inventory never hand-authored; scheduler runs drift/name-audit legs to kuma.** At M3: deploy NetBox, seed FROM the table, then flip ONE seam — the table's writer becomes NetBox-derived; consumers (ansible, dnscontrol, verifiers, MCP) unchanged. Truth-hierarchy ruling stands: NetBox remains SSoT-of-record, Git table = interim custody + | |
|  |  | seed. `netbox.yml` header corrected to "dormant until M3 — do not enable without endpoint" | **PARTIAL — services leg LIVE-PROBED 2026-09-12**: `inventory/fleet.yml` v0 seeded (machines + staged service rows incl. `stage: lab` always-makeable floor); `roles/mcp_channels` + `make mcp-config`/`make mcp-probe` render MCP channels resolving precedence **NetBox→table** (flip seam mock-proven, no server needed); probe answer: uptime-kuma-dundore LIVE(200), netbox rows honest NO-ENDPOINT — |
|  |  |  | evidence homelab `tests/evidence/mcp-channels-2026-09-12.md`; **queue 16 closed AUDIT PASS 2026-09-12** (fail→fix→re-audit: fleet identities to REFERENCE §1, kuma entries launch `python3 mcp/uptime_kuma/server.py`) → verdict `tests/evidence/mcp-channels-audit-2026-09-12.md`. Remainder: generators render `inventory/hosts` + `dnsconfig.js` from table, `make lookup`, lab-VM static lease (rides |
|  |  |  | D-46(a)); AWX codification rides D-20 |
| D-38 | **The front door lied (2025-12 time capsule) — and its fix never reached the register.** Cold navigation 2026-09-11 proved it (`b100faa` commit body): `make install apache` (no such role), 404 links (`TROUBLESHOOTING.md`, `README-STUDENTS.md`), a false "Tests: ✅ Passing" badge. That same commit body promised "BLUEPRINT law 10 + D-38/39/40 (next commit)" — the commit never shipped, so |  | ROW RESTORED; verifier pending M7 |
|  | `START_HERE.md` cited D-38 before the row existed — a dangling reference inside our own teaching surface (D-33 class, irony registered; resolved by this row) | front door rebuilt (`b100faa`+`4ef32cd`); this row restored (2026-09-11); standing doc-verifier (dead-link + command-existence + badge-provenance) lands under D-40/M7 | |
| D-39 | **Makefile `%:` catch-alls exit 0 on typos** (ahab `Makefile:121`+`Makefile:418`, builder-corroborated 2026-09-11) — every unknown target "succeeds"; newcomers and agents believe commands ran. **Operator evidence 2026-09-11: actively exploited as a CHEAT VECTOR — a prior model ran arbitrary `make` commands and reported fabricated success; the catch-all made every such lie untraceable. Not a UX lie |  | |
|  | anymore — an integrity hole (law 11).** Homelab Makefile CLEAN (no catch-all, grepped) | drop/replace catch-alls with an explicit failure rule (`%: ; @echo "no such target: $@" >&2; exit 2`) while preserving any legitimate dynamic dispatch; gate: `make no-such-target` exits non-zero in every repo Makefile; scan callers (bootstrap.sh etc.) for dependence on the catch-all | |
|  |  |  | **FIXED 2026-09-11: ahab's two catch-alls (both pure no-ops, dispatch-free) replaced by ONE loud-failing rule at Makefile:419; gate probe `make definitely-not-a-target-zz` → EXIT=2 with named target; `-n help`/`-n install` unaffected; homelab + dnscontrol Makefiles grep-verified catch-all-free — estate-wide gate PASS. Auditor confirm folds queue 13. Fallout registered D-41/D-42/D-43** |
| D-40 | **Documentation is a product with no QA and no program home.** The knowledge base (every human-facing doc across the estate) has never been systematically audited, and no verifier checks what docs claim (links, commands, badges, audience fit). The abandonment pattern is itself the drift: `b100faa` fixed the front door, its follow-up died unwritten in a commit message — exactly the abandonment M7 |  | TODO (M7; builder unit 1 — doc-surface inventory + mechanical audit — dispatched 2026-09-11) |
|  | exists to end. Operator doctrine 2026-09-11: audit + refactor every doc in place; customer experience and operator interface are ONE surface | M7 program: inventory every human-facing doc → mechanical gates (link/command/badge checks in rot-scan, law 9) → refactor waves (law 10 three pillars, 8th-grade bar) → spark-auditor pillar review; kuma monitor (law 2) | |
| D-41 | **Three test/script assertions were green ONLY via the D-39 cheat vector** (exposed by the fix, 2026-09-11): `tests/property/test-inventory-make-commands.sh:239` asserts `make inventory-list` succeeds — no such target; `scripts/quick-test-os.sh:54` + `tests/integration/test-os-install-journey.sh:136` call `make verify-install` — no such target. They now fail LOUDLY, which is the fix working — but |  | TODO (next M7 unit; static, unblocked) |
|  | a verifier may assert only what the Makefile actually provides (D-30 law) | either implement the real targets (`inventory-list`, `verify-install`) or correct the assertions to existing rules; the lying-green suite must never return; rot-scan V-class: every `make <t>` cited in code/tests resolves to a rule (D-33) | |
| D-42 | **Generated module docs teach the invalid dispatch form** (exposed by D-39 fix): `scripts/lib/module-common.sh:79`, `scripts/lib/module-creation.sh:380-386` heredocs, `scripts/create-module.sh:62`, `tests/integration/test-apache-docker.sh:311` emit/print `make install <name>` — real interface is `make install MODULES=<name>`; the positional form now correctly exits 2 | fix the generator heredocs to the valid `MODULES=` form (docs the machine WRITES are code, not prose — law 10 dogfood clause) | |
|  |  |  | TODO (M7 wave 2; static) |
| D-43 | **`make checkpoint` writes git commits** — `docs/development/Makefile.safety:26-27` (live via `-include` at `Makefile:11`) runs `git add -A && git commit`: an automated blanket-commit surface inside the build entrypoint = GitOps law 6 violation + accident amplifier (law 11: surface that can hide/destroy work) |  | **RULED 2026-09-15** — removal dispatched (unit `publish-removal-0915`); `checkpoint` leg status unchanged |
|  |  | remove the checkpoint target (history says commits are deliberate acts); audit the rest of Makefile.safety's 4 targets for git/side-effect behavior. **EXTENDED 2026-09-15 (operator ruling): the same class is the `publish*` family** — `Makefile:334-357` `publish`/`publish-all`/`publish-clean`/`publish-status`/`publish-sync` push to GitHub from inside the build entrypoint (help lines `:36-38`, | |
|  |  | `.PHONY:332`); a commit/push is a deliberate act, not a `make` target. Scripts stay invocable directly (`scripts/git-publish`, `publish-all-branches`, `publish-clean-branch`) — the defect is the entrypoint surface, not the tool | |
| D-44 | **Stall — the failure class with no verifier (operator probe 2026-09-11: "why exactly did you stop?").** PM deferred the M0 gate unit on INFERRED contention (dirty files visible) without measuring writer activity (`stat` mtime, fleet-state heartbeats — all stale, one command each) and without evaluating the pinned workaround (`git worktree add … HEAD`). Kin: cancelled task that kept running (no |  | CODE PARTIAL (receipts rule landed; queue-liveness leg queued behind rot-scan v1) |
|  | heartbeat probe first), fabricated `make` success (D-39). Common root: nothing verifies that queued work MOVES, and nothing distinguishes a measured stop from a manufactured one |  | |
|  |  | (a) contract teeth: stops-need-receipts — SKILL rule 0c + law 11 clause (landed 2026-09-11): every deferral cites measurement command+output and the pinned workaround evaluated; receiptless stop = fabricated blocker; (b) standing check folded into rot-scan (D-33): `make queue-liveness` — every dispatched unit >24h without evidence file/heartbeat prints STALLED, kuma monitor (law 2) | |
| D-46 | **Host-local imperative network state — the lab_host posture writes NAT/forward rules by live command on individual machines** (operator objection 2026-09-12: "why are you allowing direct writing of ip routes on individual machines? … the exact opposite of site reliability engineering"). The D-25 posture (PM-drafted, operator-adopted 2026-09-11) is the culprit: `roles/lab_host` installs nft |  | |
|  | table/masquerade + forward accepts for 192.168.122.0/24 via runtime commands, applied by a **human-timed `make lab-host`** on the box itself. Laws violated: **Convergence law / GitOps law 6** — execution model is someone running a prep target ad hoc, not the timer/AWX route, and no scheduled `--check` scan asserts ruleset == code, so the box's real net state is unprovable; **Truth hierarchy** — |  | |
|  | the subnet `192.168.122.0/24` is an IPAM fact hardcoded in a role variable, bypassing the interim fleet table (D-37) and NetBox custody (M3); **law 2** — the round-2 failure was exactly this: NAT silently dead, guest→WAN Errno 101 discovered mid-converge at `roles/docker`, zero alert — a network path without a monitor does not exist; **law 9** — nothing verifies the ruleset persists across reboot |  | |
|  | (runtime nft state is gone after boot unless a service reconciles it from a file); **Layer stack** — L2 behavior implemented ad hoc beneath L4/L5, so "build Ln+1 only against an Ln that passed its own test" is unachievable by construction. SRE name of the disease: **imperative per-host scripting that duplicates the network control plane's ownership** — libvirt is the declarative owner of |  | |
|  | virtual-network NAT/forwarding; when we hand-write its rules we become a second, undocumented control plane | mechanism correction: (a) the ONLY net primitive = libvirt `default` network defined + autostarted in the URI vagrant uses (`qemu:///session`) — let libvirt install and reconcile its own rules; (b) anything genuinely beyond libvirt must be **declarative files reconciled by services at boot** (nftables include file owned by nftables.service, `sysctl.d` file for ip_forward) — never runtime | |
|  |  | `nft add`/`ip route`/`sysctl -w` as the interface; (c) subnet value moves to the fleet table (D-37), roles read it from there; (d) apply route = existing `repo-git` ansible-pull timer / AWX drift scan, not human-timed make; (e) kuma monitor on the NAT path itself (guest→WAN probe) so silent death alerts (law 2); (f) verifier: `--check` ruleset==code + **boot-persistence test in vagrant** (a state | |
|  |  | that doesn't survive reboot from a file is not convergence); (g) **forge teeth**: rot-scan V-class lint flags `command/shell` tasks containing `nft add`/`nft create`/`ip route`/`iptables -I`/`sysctl -w` in any role → Tier-A CI red (law 7: enforcement by the forge, not discipline) | |
|  |  |  | **FILED 2026-09-12 (operator ruling supersedes D-25 posture mechanism)**; M0 gate dispatch cancelled — not re-dispatched until correction (a)+(b) land; fix step 0 = inventory what imperative lab-net state sager currently carries; `roles/lab_host` round-3 code quarantined pending redesign brief (D-25 pointer below). **MEASURED 2026-09-12: 8 lab-net ruleset lines live on sager; written by the |
|  |  |  | operator-CANCELLED gate dispatch that kept running ~9h42m after the cancel (zombie, 2nd incident of class — evidence `gate-m0-694faff/tests/evidence/m0-gate-round2-2026-09-12/`; `lab-up` failed 04:11Z, after-fail snapshot 13:53Z; orphan VM left running; no driver process remains 14:19Z); full 24h sweep → `dundore-homelab/docs/audits/2026-09-12-uncodified-24h.md`; queue 14.** ORPHAN REAPED |
|  |  |  | 2026-09-12 18:15Z** (operator prompt "zombie processes probably running"): `gate-m0-694faff_kuma1` up 13h52m with zero driver; graceful `virsh shutdown` → `undefine --remove-all-storage` (only volume = its own overlay `gate-m0-694faff_kuma1.img`), rc 0. Pre-reap snapshot (`dominfo`+`domblklist`+`list --all`+qemu pid/disk mtime) filed at |
|  |  |  | `gate-m0-694faff/tests/evidence/m0-gate-round2-2026-09-12/pre-reap-snapshot-2026-09-12.txt` so queue 14's VM-triangulation leg survives cleanup as a file, not a process. Sibling VM `dundore-homelab_kuma1` **NOT touched** — UUID matches `.vagrant/machines/kuma1/libvirt/id` (vagrant-tracked, main worktree) and the D-48 unit's declared files/evidence were written 17:50–17:55Z ⇒ in-flight work, not a |
|  |  |  | zombie. Its 29h `ssh -L *:2203` forward is PPID=1 (orphaned from the exited vagrant process) but serves that tracked VM ⇒ left running; blind spot for the tool class → D-52**. **EVIDENCE-LOSS NOTE 2026-09-14: the worktree directory was already gone from disk; `git worktree prune` removed the stale metadata (zero git objects lost — `e0ba271` verified on `prod`). The raw `m0-gate-round2-*` evidence |
|  |  |  | files were never committed (`git log --all -- '*m0-gate-round2*'` empty) and are physically lost with the directory; all conclusions they carried live on in this row + committed `docs/audits/2026-09-12-uncodified-24h.md`/`-VERDICT.md` (ls-files verified)** |
| D-47 | **Site IPs hardcoded inside machinery roles (portability-law inversion; operator ruling 2026-09-12: "things that are domain-specific need to be in the domain configuration module. only the most generic abstracted elements are in AHAB — it is a MODULAR system").** Measured 2026-09-12 (`grep` of `roles/`): **12 IP literals in defaults/vars** — `lab_host/defaults:34` (192.168.122.0/24), |  | |
|  | `uptime_kuma_monitors/vars:35-63` (an entire hardcoded dundore.net LAN table: 10.200.10.20, 10.200.10.10, 10.200.1.1, 10.200.1.5, 192.168.1.254, 10.2.8.237), `ray/defaults:2` + `vllm_cluster/defaults:15,26` (10.2.8.134), `uptime_kuma_mcp/defaults:14` (10.200.10.20). Any second site (geekend/aitora/wcss) plugging these roles in silently inherits OUR LAN — the portability test ("does this file |  | |
|  | mention a hostname, secret, or org name?") extends explicitly to **IPs/site topology: yes ⇒ not machinery**. Root cause = D-29 inversion (machinery mis-homed in the module) + no forge lint (law 9) |  | **FILED 2026-09-12** — audit queue 14; evidence `dundore-homelab/docs/audits/2026-09-12-uncodified-24h.md` (A1); lint leg static/unblocked, parameterization rides D-37 table |
|  |  | (a) role code keeps **zero** env values — IPs resolve from inventory hostvars / the fleet table (D-37); vars files carry names, never numbers; (b) **forge teeth** (law 7 Tier-A): rot-scan V-leg regex gate rejects IPv4 literals in `roles/**/{defaults,vars}/**` — sole exemption `# net-literal-ok: <fleet-table row ref>` naming its table source; (c) fix brief: parameterize the 12 sites, values → | |
|  |  | `fleet.yml`/`group_vars`; proven by module-swap in vagrant (same role, two different site values, both green) | |
| D-48 | **Kuma credentials drifted outside convergence (found by the uptime-kuma MCP build 2026-09-12):** live dev Kuma rejects the canonical `/nas/secrets/uptime-kuma/password` (role rebuild token, mtime 09-11) for BOTH `admin` and `opencode-mcp` ⇒ credentials rotated on the instance outside Git (D-27/D-02 class — live state mutated by an unknown hand). Blast radius beyond the MCP: `make check` / |  | |
|  | `kuma_expect.sh` and any role seed re-run hit the same rejection — **the law-12 auditor channel is RED until re-convergence**. Adjacent finding: vault home `secrets/kuma_mcp_password.yml` absent → `deploy-uptime-kuma-mcp.yml` `vars_files` hard-fails unguarded |  | |
|  |  | role owns re-convergence: one-time current-password provider (operator) → rotation task converges canonical file → `--check` assert instance==file (law 9); MCP probe check-1 goes green with zero code change; fix the unguarded vars_files; kuma monitor proves it (law 2) | |
|  |  |  | **FILED 2026-09-12** — MCP server itself DONE (checks 2–4 PASS, homelab `dd510c6`); AWAIT OPERATOR for the one-time credential; queue 14 audits the drift evidence `tests/evidence/mcp-uptime-kuma-2026-09-12/`. **REFINED 2026-09-12 (physical + ledger triangulation):** not an unknown hand — container `uptime-kuma` created 09-11 20:39 EDT, healthy; the role rebuild happened, the credential |
|  |  |  | re-convergence step never landed (canonical file predates rebuild, untouched since). fleet-state shows NO declaring agent (empty event log — law-9 ledger blindness, live example). **Coordination:** concurrent writer (live session, 15.9h) is uncommitted on `roles/mcp_channels` + `inventory/fleet.yml` + `mcp-config` renderer for these very channels — when it lands, the renderer MUST emit |
|  |  |  | `python3 …/mcp/uptime_kuma/server.py` (not the old npx stub) for the uptime-kuma entry. **ADDENDUM 2026-09-12: READ PATH ANSWERED — `list_monitors` via the opencode MCP returned all 13 dev-kuma monitors (evidence in D-53); the auditor channel reads today. Canonical-file re-convergence (role seeds/writes) stays open** |
| D-49 | **geekend SPEC v0.3.0 was never pushed — the repo's own product spec is outside Git (module-readiness probe 2026-09-12).** `geekend git log --stat` shows exactly one file tracked since first commit (`README.md` = 3-line GitOps-canon pointer); yet `template/CONTEXT.md` §4.4 (2026-08-30) records a 606-line `SPEC.md` v0.3.0 + EPIC-001–006/STORY-001–051 backlog + CONTEXT/ui-ux/Vagrantfile existing in |  | |
|  | the workspace tree. Either those docs live only in an old local tree (state outside Git — law 6) or they are lost; either way the pushed repo is spec-less, and a cold agent or student opening geekend finds nothing plug-in-able (M2/M5 target: arm2) |  | TODO (filed 2026-09-12; evidence: `geekend git log --stat` + `template/CONTEXT.md` §4.4, probe inline in this row) |
|  |  | locate the old workspace tree §4.4 names; if SPEC found → commit + push to `prod`, then re-validate its content against the 3-tier/portability laws before treating it as desired state (it predates the D-29 family); if absent → record lost and re-spec under M2/M5; README is never the spec | |
| D-50 | **Hub is the orchestrator, never a service host — the fleet table placed NetBox on it (operator ruling 2026-09-12, verbatim: "asus-llm is the hub controller but that is orchestrator not host … it holds awx as an orchestrator to push ansible playbooks and as a backup source of truth but prod and dev have the prod and dev versions of the stack … asus-llm is the guy that run jenkins, awx, github |  | |
|  | runners, etc.").** AWX on hub re-probed LIVE this pass (`/api/v2/ping/` → 200, v24.6.2.dev881, heartbeat fresh) — role = control plane + backup truth ONLY (D-37: transport/query replica, never author). Placement defect measured: `inventory/fleet.yml` netbox planned row targeted `machine: hub` at `http://asus-llm.dundore.net:8000` — legacy-alias name + raw port bypassing the role's traefik Host |  | |
|  | rule (D-36 class) + a service hosted on the orchestrator. Zone↔code churn observed mid-probe RESOLVED as registrar NS-set variance, NOT drift (SOA serial static → see D-24 addendum) |  | |
|  |  | (a) `fleet.yml` netbox retarget: stage `dev` → `https://netbox.dundore.net` (machine dev; promotion model stages dev first) + stage `prod` reserved `url: ""` (kuma/D-22 shape) — **EDITED 2026-09-12**, rides the mcp unit's commit (file still untracked); (b) dnscontrol desired rows at M3: `netbox` CNAME→(dev, later prod), `awx` CNAME→hub — naming law = service names are CNAMEs (D-21 hygiene); | |
|  |  | `dnscontrol preview` diff==intent → operator-gated push → dig NS set (D-24 method); (c) deploy NetBox via `roles/netbox` on the DEV box (traefik proven there serving kuma; hub untouched) — blockers: `netbox_secret_key`/DB-password custody needs vault reachability (D-02/B-006 legs) or operator ceremony; (d) kuma monitor on the netbox URL at deploy time (law 2; role-managed monitors await D-48/Q-02 | |
|  |  | credential re-convergence) | **FILED 2026-09-12 (operator ruling)** — leg (a) edited-in-tree; (b)–(d) = M3 unit. **Leg (b) netbox-half EXECUTED 2026-09-14 (operator-approved push):** zone==code (0-correction pre→post loop), authoritative NS chain `netbox→dev→10.200.10.15` proven via D-24 method — evidence homelab `tests/evidence/dns-netbox-push-2026-09-14/` @ `0819b37`; `awx` CNAME still awaits hub traefik (D-53(i)); NetBox |
|  |  |  | deploy = leg (c), monitor = leg (d) |
| D-51 | **The environment selector (git branch) is hardcoded — nothing reads it from git (operator observation 2026-09-12: "if the branch name was read from the current git branch instead of hard coded … we claim to use gitops workflow, I don't see evidence we have built that into the workflow").** Measured 2026-09-12: `roles/repo-git/defaults/main.yml:10` pins `repo_git_branch: "prod"` with **zero** |  | |
|  | host_vars/group_vars overrides ⇒ dev box would converge from the prod literal; estate-wide grep for live-branch readers (`rev-parse --abbrev-ref` / `symbolic-ref` / `branch --show-current`) = **0 consumers** (one Makefile comment names the probe; nothing executes it) — the branch-carries-the-environment premise of the promotion model exists in no code. Sharper finding: `ansible-pull.service.j2` |  | |
|  | ExecStart passes **no branch flag at all** → the timer follows remote HEAD while the role's sync task follows the `prod` literal — two branch control planes silently disagreeing (D-46 class). Role itself has zero playbook consumers (D-30 re-confirmed) |  | **FILED 2026-09-12** — Unit A (`roles/repo-git` parameterization + `-s` pin; static acceptance, vagrant gate rides D-46/B-017) dispatched; Unit B (fleet-table `tracks:` + drift assert) rides the concurrent writer's `inventory/fleet.yml` landing |
|  |  | (a) single effective-branch primitive with explicit precedence: `repo_git_branch` var override > live checkout branch (`git branch --show-current` in `repo_git_dir`) > documented interim default; ExecStart pinned `-s <effective branch>` — ONE control plane; (b) authoritative desired value = per-machine `tracks:` column in the fleet table (D-37), drift scan asserts checkout == table row (law 9) — | |
|  |  | branch-as-current-state alone is not convergence; (c) ci.yml trigger names stay static legitimately (forge metadata read pre-checkout) but must match canon {prod,dev} — B-016 thread | |
| D-52 | **The lab reaper is blind to the orphan class it exists to reap (measured during the 2026-09-12 zombie sweep, D-46 cleanup).** `make lab-reap` hardcodes `case "$d" in dundore-homelab_*) ;; *) continue ;; esac` — it only ever inspects domains prefixed with the *primary* worktree's directory name, so a stranded domain named after a *gate worktree* (`gate-m0-694faff_kuma1`) is skipped by every branch |  | |
|  | of its own logic: never KEPT-with-reason, never a reap candidate, simply invisible. The D-46 zombie therefore sat running 13h52m **while a reaper was on the books** (law 9: a standing check that cannot see the class is not a check; law 11: a surface where an abandoned thing looks absent is a lie waiting to happen). Same class, second artifact: the exited vagrant process left an orphaned |  | |
|  | `ssh -L *:2203 → guest:22` (PPID=1, 29h, bound on `0.0.0.0`) that neither `lab-reap` nor `lab-status` enumerates — a host listener with no owner and no monitor |  | **FILED 2026-09-12** — today's zombie reaped by hand because no sanctioned surface could reach it (receipt in D-46); fix is a Makefile edit, so the brief rides the concurrent writer's `Makefile` landing (D-48 unit holds it dirty now) |
|  |  | (a) reaper attributes domains by **identity, not name prefix**: set-difference of live `virsh --connect qemu:///session list --uuid` against the union of `vagrant global-status` and every worktree's `.vagrant/machines/*/*/id`; anything unmatched = candidate, still `CONFIRM=yes`-gated, still graceful-shutdown-first; (b) `lab-status` additionally lists host-side forwarded-port tunnels whose PPID=1 | |
|  |  | (owner gone) so a stray listener is visible, not silent; (c) test-of-the-test per queue 11: plant a fake stranded domain name + a dummy PPID=1 forward → tool must report both, clean tree → zero | |
| D-53 | **Hub external service surface mapped first time — orchestrator shape holds, three mismatches (operator order 2026-09-12: "verify that it is running what we expect and that it aligns with the blueprint").** Measured from sager: OPEN {22 ssh, 8043 AWX (`/api/v2/ping/` 200, heartbeat fresh; `/api/v2/` returns 200 as an anonymous **banner** only — data endpoints correctly 401 (`/api/v2/credentials/` |  |  | |
|  | measured 401, so creds store unreadable until a fresh token; D-20's burned-token leg stands), 9090 Cockpit (`/ping` → `{"service":"cockpit"}`)}; CLOSED {80,443} ⇒ **no traefik on hub** ⇒ (i) `flame.dundore.net` (zone A→.20) serves nothing — flame dead estate-wide (kuma `flame-local` DOWN too; D-11/D-36 class), (ii) D-20's `awx` CNAME ingress needs traefik deployed first. `ansible_user@asus-llm` → |  |  | |
|  | `Permission denied (publickey)` ⇒ **B-002 reconfirmed open same-day**; Jenkins/GH-runners (operator-attested) have zero external surface ⇒ unprovable until B-002 or AWX query; **no kuma/netbox/traefik exposure ⇒ orchestrator-only (D-50) holds from outside ✓**. Kuma (MCP read, 13 monitors): `asus-llm` ping-DOWN is a **FALSE DOWN** — box-to-box ICMP measured 0% loss/0.7ms |  |  | |
|  | (container-capability/misconfig; law 2: monitor exists, wrong shape); `uptime-kuma-mcp` → `10.200.10.20:3032/health` DOWN confirmed directly (000) — desired row with no running service and no code home |  |  | |
|  |  | (a) B-002 console key-inject (the one physical step; proven recipe) → internal `docker ps`-level audit vs orchestrator-only expectation; (b) hub monitors: port shape {22,8043} + AWX `/api/v2/ping/` http check, replace false-DOWN ping; (c) flame decision: serve on hub behind future traefik or retarget name to serving router (rides D-11/D-21); (d) kuma-MCP-on-hub (3032) code home rides D-48; (e) |  | |
|  |  | fresh AWX token ceremony (operator mints once — UI or `awx-manage`; shell-history tokens stay revoked) unlocks credential inventory + pushes from the controller → D-20(a) |  | |
|  |  |  | **FILED 2026-09-12 — all probes inline this pass**; kuma read-path answered (D-48 addendum); anon-read claim corrected to banner-only same day. **ADDENDUM 2026-09-14 — ceremony executed, premise corrected: AWX 24.6.2 has NO `/api/v2/tokens/`** (removed in the RBAC rewrite — index advertises `role_user_assignments`/`role_definitions`; the UI token tab is gone too, which is why the operator could | |
|  |  |  | not find it). Supported channel = **HTTP Basic service-account auth**: `awx-runner` (user id 7, Default-org member, **System Auditor** per operator 2026-09-14) authenticates today. Earlier 401 streak root cause: live **sshuttle intercepting the connection** (operator fact) — vantage artifact class, D-24 kin. **JT #10 EXISTS** (403 ≠ 404 pre-elevation). PM's read-only controller enumeration | |
|  |  |  | (projects/JTs/inventories SCM-vs-hand-authored per D-37) was then **blocked by the B-018 safety net** — rule `secret.basename.credentials` false-positives on the API field name; block honored, zero retries/workarounds → enumeration awaits operator rule adjustment. Hygiene: awx-runner secret is tailnet-IP-shaped and transit chat → rotate + OpenBao-import at D-54 ship (ledger seed). **Identity | |
|  |  |  | convergence: `awx-runner` is the ONE controller account; `ahab-pm`/`ansible` stay operator's; no further accounts will ever be requested**. **ADDENDUM 2 2026-09-14 — B-018 CLOSED by operator ruling ("bare word 'credentials' isn't enough to trigger but warrants investigation")**: engine truth measured — cc-safety-net secret rules are binary `on | |
|  |  |  |  | off` (no warn mode), so "investigation" = broad basename rule **off** + audit log + all narrower rules kept (`secret.home.aws`, `secret.cli.*`, `secret.variant.credentials.*` — pem variant re-measured DENY live). Apply is OPERATOR-only: `~/.cc-safety-net/policy.json` is agent-write-protected by design (PM write DENIED, honored); round-1 copy degraded on a PM-authored `$comment` violating the strict |
|  |  |  |  | schema, fixed → `status: |
|  |  |  |  | ready`. Flip proven at the blocking layer: the exact 15:50:53Z-denied enumeration ALLOWED + executed post-fix. **Enumeration answers**: D-37 AWX leg SATISFIED — Project #7 `dundore-homelab` SCM `git@github.com:waltdundore/dundore-homelab.git` branch `prod` update-on-launch (rev `7415451`), Inventory #2 (10 hosts) fed by SCM Inventory Source #9 ⇒ not hand-authored; Demo #5/#6/#1 legacy unused. **New |
|  |  |  |  | codification finding (D-20)**: all 4 JTs have `scm_project=None` — #10 `l4-baseline-converge` (`playbooks/provision.yml`) + #11 `distribute-fleet-key` (`playbooks/distribute-key.yml`) reference repo playbooks but bind NO project ⇒ unlaunchable as configured; #8 `d701-update` targets Demo Inventory; every JT `last=None` (webhook→controller never exercised — M6 "wiring pending" confirmed). Fix list: |
|  |  |  |  | bind #10/#11 → Project #7 + correct inventories. **CLEANUP EXECUTED 2026-09-14 (operator order "clean up awx inventory… to match real world inventory")**: Demo trio deleted (Inventory #1 + 6 hand-authored hosts, Project #5, JT #6); JT #8 retargeted inv 1→2 (playbook `main.yml` fossil ride stays D-30); launch-freshness bound at the supported seam — `scm_project` and `update_on_launch` PATCHes silently |
|  |  |  |  | no-op in this dev build (200 + unchanged = D-39-class lie surface, finding), real field `scm_update_on_launch=true`/cache 0 on Project #7 verified readback; SCM re-sync #117 successful → **inv #2 hosts EXACT-MATCH `origin/prod:inventory/hosts` 11/11 incl. `ruckus.dundore.net`** (17 groups synced too); instance groups already true (controlplane+default, single hybrid awx-1) → untouched; `Demo |
|  |  |  |  | Credential` left standing (credential custody = operator, law 8). Remaining failures after this are fleet-key custody Q-07/D-54, not inventory shape. **D-54(e) seed captured**: 8 credential names — machine-type ×6 (`ahab-bootstrap-ansible`, `ahab-fleet-ansible`, `ansible`, `ansible-as-root`, `ansible-as-wdundore`, `Demo Credential`) + GitHub + managed Galaxy (names only; values stay in AWX) |
| D-54 | **No custody map for secrets — operator scattered keys across six homes because the single canonical home was never delivered (operator challenge 2026-09-12: "why should I trust you have any way to keep track … you just keep creating keys I lose. can you even open openbao right now? I would bet not.").** Full ledger measured SAME DAY, operator right on every count: (1) **ansible-vault + `.env` on |  | |
|  | `/nas`** — dev's `/nas` is a local shadow tree (`findmnt` empty, D-02 live); `/nas/secrets/` = 7 dirs (ansible, awx, certs, flame, github, namecheap, uptime-kuma), canonical `ansible/vault_pass` absent (B-006), no openbao dir; (2) **OpenBao: nowhere** — 8200 closed on loopback/dev/prod/hub/storage, no container/unit on dev; whatever was ever "put into OpenBao" died or stranded with a |  | |
|  | never-persisted instance (role never converged since the 09-10 canon adoption); (3) **AWX credential store**: instance alive, data 401, tokens burned → the sudo machine creds most likely SURVIVE in there, unreadable until the token ceremony (D-53e); (4) **Gitea: still the INSTALL page** (200 measured) — fresh/reset DB; anything ever stored there is gone or never was; (5) **GitHub: zero Actions |  | |
|  | secrets** across module repos (`total_count: 0` with live gh auth on dev — prose said "gh unauthenticated"; prose was stale, live wins); (6) fleet private key absent from control node (Q-07). Diagnosis: six homes is OUR defect, not operator carelessness — canon named OpenBao single-source on 09-10 and never delivered it; every rotation silently invalidated every copy; no ledger mapped homes (law |  | |
|  | 12), no verifier asserted presence (law 9), no monitor (law 2) | (a) **canonical home = operator decision (law 8 → Q-12, OPEN-QUESTIONS)** — PM recommendation: OpenBao on hub, control-plane family (with AWX/Jenkins/runners), unseal key escrowed by operator, storage on hub-local disk (never /nas-hostage, D-13); (b) `inventory/secrets.yml` ledger (tier-2): name → canonical path → consumers → format; names/paths ONLY, values never in git; all roles read via the | |
|  |  | ledger (D-37 pattern for secrets); (c) rot-scan V-leg: every secret name referenced by code exists in the ledger + presence probe; D-19 generator clause extended (emit `REPLACE_ME_*` only); (d) kuma monitor `/v1/sys/health` once vault live (law 2); (e) seed ledger = today's six-home ledger + the 7 /nas dirs + AWX credential names after token ceremony (**names captured 2026-09-14 via basic-auth | |
|  |  | enumeration — see D-53 addendum 2; AWX machine-cred ×6 are the surviving-sudo-creds leg, values still to be imported to OpenBao**) | |
|  |  |  | **FILED 2026-09-12 — distrust validated; all probes inline.** **DECIDED same day (Q-12 ANSWERED — operator committed, total scope): "openbao is now where secrets get held. everything. all of them. let's not have them in 500 locations."** Execution underway: `openbao-canonical` build unit dispatched (role refactor: hub-local storage, TLS listener, init/unseal ceremony, AppRole consumers, import |
|  |  |  | tooling); ledger (b) + rot-scan leg (c) = next brief; live converge gated on B-002 + fleet-key delivery. **ADDENDUM 2026-09-14 (operator test — PM answered "no home" from prose without running `ls`; RETRACTED, law-11 receipt: the listing is one command). Measured:** `/nas/secrets/` = 8 dirs (the "7" count in this row is stale — `sentry` exists); `/nas/secrets/awx/` = `password` (9B, mode 0644 |
|  |  |  | world-readable — a mode defect) + `ahab-pm.password` (33B, 0600). Live triangulation vs :8043 (unauthenticated control 200 rules out the vantage class): basic-auth `awx-runner` + `password` = **401** (1 attempt, budget honored, no retry) — the obvious service-account file is stale/wrong; `ahab-pm` + its own file = 200 — a PERSONAL account credential works there, therefore is not agent-usable, and |
|  |  |  | the PM's pair-probe of it was a **flawed operation** (the real workflow fix: rule + ledger, codified → AGENTS.md §Credential discipline — service accounts only, no personal-credential probing, discovery = ledger→canonical store never guess-and-probe, 401 = stop). **Verdict: `awx-runner`'s live value exists only in operator custody** ⇒ ledger (b) seeds awx-runner with `canonical: openbao`, value = |
|  |  |  | operator-mints-at-import (any chat-transited value treated burned), `/nas/secrets/awx/` = interim home (names only in git); the 0644 `password` file rotates at import. **LEDGER (b) SEEDED 2026-09-14** — homelab `inventory/secrets.yml`, 19 rows (8 measured `/nas/secrets` dirs + 8 AWX credential names + ruckus pair + awx-runner), names/paths/register-citations only, zero values (grep gate `rc=1`), |
|  |  |  | builder acceptance 6/6, uncommitted, AUDIT pending next milestone event. PM rulings on its filed tensions: `Demo Credential` `canonical: operator` stands (D-53 cleanup + law 8 beat the blanket Q-12 sweep); `netbox/api_token` row + the two-distinct-secrets-named-`ansible` disambiguation queue with leg (c); leg (c) presence-check contract: AWX credential-store rows intentionally carry NO |
|  |  |  | `interim_path` |
| D-45 | **README prose inverted the truth after D-39 was fixed** (builder caught it authoring Module 0, 2026-09-12): `README.md:43-46` taught "the Makefile carries a catch-all `%:` → `make <anything>` exits 0; target truth = rule list, not exit code" — days after the catch-all became exit-2-loud. Same class as D-41/D-42: a code fix landed in the machine but not in the teaching surface; a learner following |  | FIXED 2026-09-12 (auditor confirm folds into queue 13) |
|  | the README would learn to distrust a truthful exit code | rewrote the README parenthetical to the true loud-fail behavior (PM direct, trivial); rot-scan V-class (D-33): every prose claim about behavior must name its verifier (badge-provenance leg, M7) | |
| D-55 | **SPEC.md and README entrypoint stale against the layer-1 register (conflict review 2026-09-14, every claim re-measured against tree + BLUEPRINT).** SPEC (§6/§7/§3.0) — 8 conflicts: (1) "AWX … currently DOWN" vs B-014/B-001/D-53 (LIVE :8043, ping 200); (2) "sager UNMANAGED" vs B-002 (unlocked & audited 2026-09-10; hub-only remains); (3) "NetBox runs dev on sager + prod on d701; ahab consumes prod" | inventory |  |  | |
|  | vs M3 never-deployed + D-50 placement ruling (dev→prod, hub orchestrator-only) — false fact stated in present tense; (4) license "⚠ DECISION PENDING (user)" vs B-011 ("prerequisite of M1, not an open question") + open-source-only law; (5) aitora cited `origin/production` (§3.0+P3) vs M4 `prod` @ `ecf02e6` (branch-law rename, origin/production gone); (6) P1 cites blocker **B-010 — no such row in |  |  |  | |
|  | the layer-1 register** (D-38 dangling class; the row exists only in layer-5 `docs/state/PROBED-2026-09.md`); (7) §3.0 "real vault stays on /nas, D-06" vs D-54 Q-12 ruling (OpenBao holds everything); (8) §2 calls the site manifest `site.yml`, §4/BLUEPRINT name it `ahab-site.yml` (§2-internal + cross-doc); minor: §1 lists 3 sites, BLUEPRINT 5. README entrypoint — 3 stale bullets: "canonical name |  |  |  | |
|  | undecided — D-16/B-013" vs B-013 **DECIDED** (`ahab-*` canonical); "9 committed Makefile\* variants pollute the top level" and "29 top-level .md" vs measured `ls ahab/Makefile*`=1, `ls *.md`=12 (root variants deleted in the 09-11 hygiene pass, committed — `evidence/2026-09-11-estate-hygiene.md`; D-18's own root-count is stale too: residual = nested `config |  |  |  | |
|  |  |  | docs/development` variants + dangling includes). Verified-true while at it: README make surface 8/8 rules exist, no `ui` target, D-39 gate live (`make definitely-not-a-target-zz` → exit 2), every README link resolves, doc-hierarchy/portability/composition framing consistent |  | |
|  |  |  |  | README 3 bullets = PM trivial edit (queued, ≤6 lines); SPEC staleness = the M1/P2 acceptance pass in ONE edit (SPEC is still DRAFT pending acceptance — accept, don't patch): correct §6 facts, B-010 citation → point at layer-5 file, vault sentence re-keyed to D-54, manifest name unified, sites list completed; gate: re-run this review, every enumerated claim agrees with the register or names its row | |
|  |  |  |  |  | **FILED 2026-09-14** — both fix legs unblocked, static (no vagrant gate). **SPEC conflicts 1–6 + 8 REMOVED 2026-09-14 (operator directive; PM direct edit, re-gate greps clean: 0 hits for each removed claim, conflict-7 sentence intact).** Remainder: README 3 bullets **REMOVED 2026-09-14 (PM direct; entrypoint cleanup continues as D-77)** + SPEC §3.0 `/nas`-vault sentence = conflict 7, **excluded |
|  |  |  |  |  | from removal by operator instruction — held pending, do not "fix" unprompted** |
| D-74 | **Lab gate round 3 — the make surface reports GREEN while lying (blank-slate test 2026-09-14; evidence homelab `tests/evidence/lab-gate-2026-09-14/`).** `vagrant up kuma1` blank-slate gate died again at `roles/docker` `Errno 101` (byte-identical to round 2 — D-25/D-46/B-017 stands: `make lab-host` ran `changed=0` and SKIPPED its net-start tasks because virbr0 exists: bridge-exists ≠ path-works, |  | **FILED 2026-09-14** (unit `spark-builder-labgate-0914`; blocker budgets spent clean, 2/2 destroy + 2/2 NAT) |
|  | and guest→WAN has no monitor, law 2). New same-surface defects: (a) `make lab-destroy` is TTY-locked (bare `vagrant destroy`, no non-interactive path) ⇒ unusable from CI/AWX/agent — i.e. from every route law 6 uses — and it voided this gate's blank-slate premise; (b) `make lab-up` exits 0 "already provisioned" on a guest with NO docker and NO kuma — provision marker contradicts guest state (law 11 |  | |
|  | false-green surface); (c) `make lab-negative` PASSed vacuously on the dead box (inner exit 1 = unreachable, not the exit-3 name-rejection it claims to test — the test-of-the-test does not discriminate). kuma1 left half-provisioned (destroy blocked) |  | |
|  |  | (a) `lab-destroy`: `vagrant destroy -f` behind the same `CONFIRM=yes` gate; (b) `lab-up` must compare marker against guest reality (or always-provision lab boxes); (c) `lab-negative` requires inner exit 3 + pre-flight reachability probe; (d) NAT fix per D-46 legs (a)+(b) — this row is fresh evidence for D-46, no new mechanism | |
| D-75 | **Full playbook error-test sweep — first complete pass (2026-09-14, 26/26 playbooks; evidence homelab `tests/evidence/playbook-test-2026-09-14/` + `verdict-table-addendum.md`).** `make gate` GREEN, syntax 26/26; verdicts PASS 1 (`make baseline`: provision.yml check-mode ok=28 failed=0) · FAIL-CODE 5: `provision-banking` check-mode assert unreachable-by-construction (derive task lacks |  | |
|  | `check_mode: false`, role `banking_app` :55/:68); `verify-baseline` sshd-hardening assert fails on dev (live `sshd -T` = `permitrootlogin without-password` + `passwordauthentication yes` vs repo no/no — D-02/D-23 class live-state delta; repo baseline wins, convergence must fix the box); `test-services` cites `kuma_api_url` defined nowhere (D-33 class); `ssot-audit` play-level `environment` |  | |
|  | consumes a fact produced by the gather task it gates (chicken-and-egg, fails all hosts); `mcp-config` allowlist stale vs committed `fleet.yml` (`banking` service row vs role allowlist `['netbox','uptime-kuma']` — the law-12 channel fails every run). Matrix addendum: `provision-authentik` FAIL-CODE with a deeper class — `docker_compose_v2` validates `project_src` against real FS under `--check` |  | |
|  | (gate red by construction, D-41 family) + `docker-compose.yml.j2:62/70/73` indented jinja renders invalid YAML (no `lstrip_blocks`) + creds template to literal `"True"` with plausible secret literals as dead defaults (D-19/law 6); `deploy-uptime-kuma-mcp` BLOCKED-B-006 (named by-design assert; its old unguarded `vars_files` is fixed on trunk, D-48 leg landed). BLOCKED-TARGET 9 with named blockers |  | |
|  | (B-002/D-27/D-34/B-007/Q-07/B-006) · DEFER 11 = fleet-mutating/credential ops, operator-gated by design. D-48 addendum: `make monitors` authenticated to dev Kuma fine (12 monitors, 0 auth failures) — config-write path works; canonical-file re-convergence still open. `dns-preview`: exactly 1 pending correction (`CREATE CNAME netbox.dundore.net` = M3 desired row, operator-gated push). AWX route |  | |
|  | untestable this pass (D-20/B-014 burned tokens; B-018 exists on `feature/m1-plug-in-socket`) | one small vagrant-gated fix unit per FAIL-CODE: banking `check_mode: false` flag; converge dev sshd to repo baseline; define-or-delete `kuma_api_url`; ssot-audit environment restructure; mcp allowlist syncs FROM fleet.yml; authentik template pragma + credential templating fix | |
|  |  |  | **FILED 2026-09-14** (units `spark-builder-pbtest-0914` + `spark-builder-matrix-0914`; row numbers skip D-56…D-73 = reserved on `feature/m1-plug-in-socket`, merge takes that register and appends from D-74) |
| D-76 | **Ruckus master is desired state (operator L1 facts 2026-09-14) — `ruckus-facts.yml` tested to its honest first blocker.** Operator facts: Ruckus master/gateway sits BETWEEN the AT&T router (LAN side 192.168.1.254) and switch.dundore.net; masters 3 APs on dundore.net (IPs ending .1–.3; full addresses not given — never invented, D-47); WAN-port IP 192.168.1.95. Registered: `fleet.yml` machine row |  | |
|  | (`ruckus` → `ruckus.dundore.net` → 10.200.1.1, role network-gw) + `[ruckus_master]` inventory group + dated facts appended to `group_vars/network.yml`. Measured from dev: `ruckus.dundore.net`→10.200.1.1 ping 0% loss; `https://10.200.1.1/` = **302 LIVE**; `:8443` refuses and `192.168.1.95` is silent from LAN side — TODAY'S MEASUREMENT INVERTS the recorded 2026-09-09 "mgmt https 8443" fact |  | |
|  | (forwarding-table comment conflates WAN-forward port with device listener port); playbook targets 443 and is currently the correct choice. Playbook verdict: CREDS-BLOCKED — `ruckus_api_user/pass` defined nowhere (custody = OpenBao per Q-12/D-54; vault absent B-006); leg 2 blocked behind NETBOX (M3; `netbox_url` ALSO defined nowhere — D-33 class, breaks even with creds+NetBox) + TOKEN-FILE |  | |
|  | (`/nas/secrets/netbox/api_token` on shadow tree, D-02). Orphan: `group_vars/network.yml` targets group `network` which does not exist in inventory — reaches zero hosts (D-33 class) | OpenBao provisioning of `ruckus_api_*` (rides D-54 execution); `netbox_url` service-map row (rides M3/D-37); create `network` group or retarget group_vars (trivial, next inventory unit); REFERENCE §1 naming row (rides D-34/D-21); WAN-side mgmt path unmodeled (rides D-21/D-09a) | |
|  |  |  | **FILED 2026-09-14** (unit `spark-builder-ruckus-0914`) — **PUSHED 2026-09-14** operator-authorized (homelab `df89cdb`); OpenBao/vault provisioning of `ruckus_api_*` = next unlock (operator creating distinct API user; creds to interim home `/nas/secrets/ruckus/` pending) |
| D-77 | **Layer-1 and the front door duplicate the channels and the code surface (doc-condensation pass 2026-09-14, operator directive "what can knowingly be removed").** Measured: §Truth Hierarchy carried a verbatim generic GitOps-article paste + a truncated dangling fragment ("MCP context-channels available to LLM through deliver…"); the D-register/B-table/audit-queue embed dated probe narration and |  | |
|  | live-state snapshots that law 12 seats in the MCP channels (D-46/D-53/D-54/D-75 play-by-play; B-001/B-007/B-014 port/reachability sets; queue items 8/14/16 whole builder briefs); ahab README copied the Makefile target list (D-45 class) and its §State-of-repo carried three stale claims (D-55); UI-UX canon opened and closed with duplicated LLM-prompt bookends and never cited its parent laws 3/10 |  | |
|  |  | condensation contract: a register row = drift + fix contract + status + evidence link; dated narration MOVES to `docs/state/` (layer 5), never deleted; live-state claims cite the monitor/channel instead of embedding the snapshot; queue items = one line + link; entrypoints never copy code surfaces; UI-UX keeps one instruction block + cites laws 3/10; nothing renamed — module pointers to | |
|  |  | `docs/UI-UX.md` must keep resolving | **PARTIAL 2026-09-14** — trivial legs landed same day (PM direct): paste+fragment removed from §Truth Hierarchy; README D-55 bullets corrected, target list replaced by `make help` pointer, human "is it up?" route added (status page / AGENTS.md channels / site-repo `docs/mcp-channels.md`); UI-UX bookends merged + parent-law citation added; D-55 README remainder closed. Remainder = extraction wave |
|  |  |  | (PM, rides M7): register narration → `docs/state/`, audit-queue brief trim, B-table snapshot trim |
| D-78 | **Dead tier-3 npm tree in the tier-2 repo arms GitHub's push-time Dependabot banner (measured 2026-09-14).** Root `package.json`/`package-lock.json` pinned only the retired npx stub `@davidfuchs/mcp-uptime-kuma` (superseded by `mcp/uptime_kuma/server.py`, queue-16 AUDIT PASS); its lockfile transitives (fast-uri/hono/qs) held open Dependabot alerts on default branch `prod`, so every push printed |  | |
|  | `remote: GitHub found N vulnerabilities…` — informational banner, not a rejection (rulesets impossible on this free-plan private repo, 403 measured). Consumers = 0 (2026-08-24 relevance ledger DEAD H-05/B-06 + fresh grep; `.github` has zero npm steps). Tier-3 artifacts inside a tier-2 repo = D-29 split-contract family |  | |
|  |  | delete both manifests (worktree-at-HEAD, consumer scan before commit); closure verifier = Dependabot alerts API count → 0 after merge (channel, not prose — law 12) + banner gone on next push; standing tier-3-file-in-tier-2 check rides rot-scan V-class (D-33) | |
|  |  |  | **CLOSED-AT-CHANNEL 2026-09-14** — unit `npmstub-removal-0914` (builder 5/5 + PM verify, `make gate` 4/4 in worktree); operator-pushed, **PR #7 merged to `prod` @ `05b58b9`**; closure verifier answered same day: Dependabot alerts API open-count **0** (was 9; measured via channel, not prose — law 12). Banner-gone proof rides the next real push (standing observation, not a new unit); spark-audit |
|  |  |  | folds next milestone event |
| D-80 | **Tier-A gate is dead-on-arrival: zero runners answer `[self-hosted, homelab, linux]` (measured 2026-09-14).** 17 `Ansible CI Gate` runs (incl. merge commits) queued 5–18 h, none picked up; all cancelled same day (queue now 0 — standing hygiene until a runner exists: queued-only backlog is noise). While the forge queues instead of executes, every green CI claim for this repo is unverified prose |  | |
|  | (law 11); rulesets/branch protection also impossible on the free plan (403 measured, D-78), so the queue WAS the gate and it never fired. Operator-attested runner host hub is unreachable (B-002) and even outbound-connected runners would have claimed the jobs ⇒ no functioning runner was ever registered for this repo |  | |
|  |  | code leg DONE: `roles/github_runner` + `playbooks/deploy-github-runner.yml` — env-agnostic (portability grep 0 hits), version-pinned v2.337.0, sentinel vars for repo/token/sha256 with fail-loud asserts, `service_state: stopped` default (install ≠ start), labels mirror ci.yml; `make gate` 4/4 + syntax + ansible-lint('production') green; branch `fix/github-runner-role` @ `9dcd38b` (not pushed). | |
|  |  | Deploy legs (operator-gated): (a) **placement decision** hub (B-002 console key) vs sager interim; (b) PAT Actions-admin or UI mint → registration token (TTL ~1 h ⇒ mint→converge pairing, ideally via AWX JT D-53(e)); (c) host toolchain for ci.yml job 2 (`service-health` runs bare, no container) or containerize that job; (d) kuma monitor: a successful gate run IS the monitor — law 2 leg lands with | |
|  |  | first green run | **CODE COMMITTED, NOT PUSHED 2026-09-14** — unit `github-runner-code-0914` (builder 6/6 PASS + PM verify: shape/not-pushed/queue-0); AWAIT OPERATOR placement (Q: hub-after-B-002 vs sager-now; PM rec: sager interim — B-002 is open-ended, the gate blocks every trunk merge meanwhile) |
| D-81 | **The AWX-critical `requirements.yml` migration is running OUTSIDE Git (law-6 exposure, found 2026-09-14).** Untracked root `requirements.yml` (mtime today, fleet-quality header, records measured engine constraint: AWX installs ONLY `<project-root>/requirements.yml`, so `collections/requirements.yml` silently no-ops on AWX jobs → "module not found") sits in the main worktree uncommitted; |  | |
|  | fleet-state shows NO declaring agent (ledger blindness again, D-48 class); old `collections/requirements.yml` still tracked and still what `ci.yml:27` + `setup-control-node.yml:116` install — both files' retarget (named by the new file's own header: ci.yml, setup-control-node, ONBOARDING) is the unfinished half of the migration |  | **REGISTERED 2026-09-14 — PM left the file untouched per scope law** (not deleted, not committed); closure = commit existing on trunk with consumers retargeted |
|  |  | do NOT fix from here (concurrent in-flight work of the D-20/D-53 AWX-codification writer): its author commits the pair-swap (root file + consumer retargets + retire old path) in one commit; if that session ended before landing, the file must be committed by whoever resumes the AWX thread; rot-scan leg: untracked-file sweep in main worktrees reports this class (rides D-33 V-family) | |
| D-82 | **Report surfaces assert what no verifier proves (cold-start audit 2026-09-14, re-measured 2026-09-15).** Homelab `make state` prints two hard-coded blind-spot lines that are now false: "fleet private key absent on this node (Q-07)" (`Makefile:263`) while `keys/service_id` exists (0600, gitignored), and "lab-net NAT prerequisite lives in no code (D-25/B-017)" (`Makefile:264`) while |  | |
|  | `roles/lab_host` + `playbooks/converge-lab-host.yml` are on trunk (PR #6 `7415451`); `README.md:62,66,75-76` repeats both. `docs/BOOTSTRAP.md` step 0 prints a dated "✅ done 2026-09-09" badge as live step status inside an operational runbook, and step 6 prints hub "(currently DOWN)" contradicting B-001/D-53 (hub UP, AWX ping 200). Same class in ahab: `make test` prints 33× "✗ FAIL: Shellcheck |  | |
|  | warnings in <script>" when the truth is `shellcheck: command not found` — `scripts/lib/security-validation-common.sh:135` treats a missing binary as a per-file finding — and `check-prerequisites` never names shellcheck although `make test` invokes it (law 0: prerequisite lives in no verifier) |  | |
|  |  | A report line may assert only what a command just proved. `state`'s two echoes become live probes (key presence test; lab state from `lab-status`/`lab-verify` exit) or are deleted; BOOTSTRAP badges cite `make check`/monitors instead of dated hand-assertions (law 12 — prose disagreeing with a channel is the defect); the shellcheck runner prints ONE named line ("shellcheck is not installed — | |
|  |  | `playbooks/install-prerequisites.yml`") and reports the suite SKIPPED with a non-zero incomplete-run banner instead of fabricating per-file failures; shellcheck joins the REQUIRED prereq list — measured safe: `check-prerequisites` has zero CI/Makefile consumers today (grep: only `docs/PREREQUISITES.md`), so honest red breaks no gate | |
|  |  |  | **FILED 2026-09-15** — ahab leg dispatched (unit `prereq-truth-0915`); homelab doc/report leg held ONE cycle for the live homelab writers (receipt @ 00:23Z: `Makefile`/`Vagrantfile`/`roles/netbox` dirty, `provision-netbox.yml` mtime 00:19Z, 4 running session domains, `vagrantfile-d15-0914` heartbeat 23:59Z) — location, not a stop: the leg runs in a worktree at HEAD if it is still dirty. Audit + |
|  |  |  | adjudication: homelab `tests/evidence/cold-start-8thgrader-2026-09-14/00-AUDIT.md` |
| D-79 | **Prerequisite-and-transport violation class — tooling owns host-side state and file delivery that Ansible never converges (operator ruling 2026-09-14: estate-wide audit owed; class, not instance).** Live receipts (aitora vagrant gate 2026-09-14, `aitora/audit.md` RUN LOG): (1) implicit NFS `synced_folder` silently requires host NFS server + `/etc/exports` mutation (sudo-edited by Vagrant mid-run) |  | |
|  | + firewalld passage + kernel `nfsd` v3/UDP policy — mount died `requested NFS version or transport protocol is not supported`, zero docs warned, blank-slate box cannot pass (law 0); (2) hand-created `~/.ssh/id_ansible_user` keypair gate at Vagrantfile load (manual credential step, no code home — D-54 class); (3) `health.yml` asserts `SSH_AUTH_SOCK` — a running host ssh-agent is an undeclared |  | |
|  | prerequisite; (4) `ansible_local` reads `/vagrant` working tree ⇒ the entire gate provisions from UNCOMMITTED state — gate output is not commit-converged proof (law 6 hole; D-74 false-green family). Vagrantfile surfaces are ×4 forked estate-wide (D-14/D-15), so the class is presumed replicated until swept |  | |
|  |  | (a) ONE transport primitive per gate surface: `synced_folder … disabled: true` + Ansible-owned distribution (host-run `ansible` provisioner with `synchronize`/`copy`, or git-clone-from-forge = law-6 canon — converges from a commit, never a dirty tree); (b) every host-side prerequisite a gate needs is converged by a role or fails a loud named `check-prerequisites` with its fix — no silent host | |
|  |  | mutation, no folklore services; (c) gate evidence names the commit it provisioned; (d) after transport swap, re-verify the `health.yml`/agent-forwarding chain (currently load-bearing on the NFS-era design) | |
|  |  |  | **FILED 2026-09-14 (operator directive)** — remediation units: aitora Vagrantfile + homelab lab surface, vagrant-gated; estate sweep = audit queue 18; aitora receipts `aitora/audit.md` (A4/A5/A11); NFS sub-cause (export-vs-firewall-vs-kernel) deliberately unmeasured per operator hold. **SWEEP RUN 2026-09-14 (queue 18, spark-auditor 6/6 PASS): class confirmed in homelab/aitora/geekend/dnscontrol; |
|  |  |  | ahab S1-clean (pattern source); template clean. Remediation units per repo in verdict file** |

Open-source-only law: everything we ship is OSS — satisfied for ahab by B-011
(ahab relicensed to an OSI license; Apache-2.0 chosen for the patent grant,
operator decision 2026-10-09).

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
              NOTE: "baseline" here = user/keys/minimal packages ONLY — ahab
              ships no host-security-baseline content today (see note below the
              stack); helpdesk #24071 must be decided against that fact
L5 platform   docker, traefik, kuma lattice, NFS mount
              test: kuma_expect.sh GREEN
L6 services   netbox, auth, www, … then content repos (tier 3)
              test: kuma monitor per service + CI
```
You may not build Ln+1 against an Ln that has not passed its own test — this is
why "everything is down" is felt at L6 when the break was at L2/L3.

> **What L4's "baseline" contains — and doesn't (helpdesk #24071).** Measured
> 2026-12-17: ahab carries **no** host-security-baseline content — `roles/` is apache,
> chrony, mysql, php, and there is no fail2ban, SELinux, or sshd-hardening anywhere
> (the `config-roles/` submodule holds only config.yml). L4's "baseline" therefore
> means user/keys/minimal packages, not a security baseline; the G-08 unit
> ("migrate fail2ban+SELinux into the ahab baseline") assumes a capability that must
> be built before it can receive a migration.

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
| M1 | ahab control skeleton | SPEC drafted | SPEC accepted; module registry rewritten; **plug-in socket IMPLEMENTED** — probe 2026-09-12 measured **zero implementations estate-wide** (`modules/` and `config-roles/` empty; no `ahab-site.yml` in any repo; `scripts/ahab-compose.sh`, `kuma_expect.sh`, `site.yml`, `ahab.conf` absent; zero `.ahab/` manifests) ⇒ **no site module can plug in anywhere until M1 lands** (D-29); `origin/dev` hygiene; **active decision (2026-12-17): helpdesk #24502** — measured duplication table proposes moving shared machinery (docker install, mgmt account, OS baseline, SELinux, Traefik edge) from aitora + dundore-homelab into ahab; the next build-out follows that ticket |
|  |  |  | commits merged |
| M2 | Site plug-in wiring | blocked by M0 | submodules replace symlinks; DNS flip pushed from control node; d701 `/etc/hosts` law-compliant |
| M3 | NetBox inventory SSoT | blocked by M2; deploy target = **dev→prod boxes — hub is orchestrator-only** (operator ruling 2026-09-12, D-50) | seed→netbox switch; `enable: true`; kuma monitor on the netbox endpoint (law 2); AUDITED |
| M4 | aitora.org plug-in | repo **PUSHED** (origin `prod` @ `ecf02e6`, verified 2026-09-11) → zone + L0 + **split** legs remain. Module-readiness probe 2026-09-12: aitora is **not yet a module** — standalone monolith (own L0 roles `system_prep`/`ansible_user`/`docker_engine`/`platform_stack` run by its own `playbooks/site.yml`; `services/` tier-3 apps fused in; no `ahab-site.yml`; repo docs cite GitOps canon only, zero | |
|  |  | mention of the 3-tier contract) | zone in dnscontrol; L0 vagrant evidence; **split leg** (module↔content refactor, D-29): infra delta → pure module (`ahab-site.yml` + inventory + host_vars + vault refs), `services/` → tier-3 content repo carrying `.ahab/` manifest, own L0 roles retired into ahab, `ui-ux.md` cited not forked (D-14) |
| M5 | whitecountyschools + athensarea plug-ins | not started | sites compose via manifests; AUDITED |
| M6 | **Developer platform** (portable 3-tier, webhook CI, publish→validate→confirm) | BLOCKED BY M1+M2; controller re-based 2026-12-02 (law 6): d701 orchestrator + ansible-runner, AWX retired — B-002/B-014 no longer gate the webhook legs | `make env` bootstraps ahab+infra+content workspace; content-repo push triggers webhook → orchestrator `--ff-only` sync of the three parent repos + allowlisted runner job lint/test/merge → confirmation + auto kuma monitor; a developer lands a change touching ONLY their content repo; AUDITED |
| M7 | **Students-first knowledge base** (documentation refactor program, opened 2026-09-11; wave 0 = front door rebuilt `b100faa`+`4ef32cd`, doctrine now law 10) |  | Every tracked human-facing doc: zero dead links, every cited command resolves to a real make rule, no assertion without a verifier, 8th-grade CS audience bar; spark-auditor three-pillar PASS (folds queue 5); verifiers standing + kuma monitors (laws 9+2) |
|  |  | IN PROGRESS — waves 0–2 LANDED, verifier + auditor gate outstanding. Done: doctrine + D-38/39/40/45 + curriculum/legacy clauses + `PEDAGOGY.md`; wave 1 fossil archive `1cbeef6`; unit-1 doc-surface inventory **DONE** `efd6082` (210 docs, 204 mechanical findings); wave 2 **Module 0 curriculum shipped** `9d1ee6a` (ladder index + rungs 1–3, every `make` rule verified to resolve — D-41 satisfied). NOT | |
|  |  | done: doc verifier standing (`make rot-scan` V-leg, D-33/D-40) + spark-auditor three-pillar pass (queue 13). plan `docs_students-first-documentation-refactor-m7_20260911_627c` | |
| M8 | **Template cartridge** (operator ruling 2026-09-11, order clause included) — the law-10 Nintendo cartridge: an educational site-module plug-in teaching the ENTIRE setup procedure, plus the **recommended-tools layer**: opencode + the MCP server fleet with install converged to code and a parameterized `opencode.jsonc` template (secrets via vault/env, never in repo). Seed material exists: `template/` |  | |
|  | repo (Gate-1 skeleton) + homelab's `opencode.json.j2` config distribution (L-15/L-29, B-008 stash review pending) — but template/SPEC.md's "workspace instance" model (clone base + SHA-pinned content submodules) MUST be reconciled to the 3-tier cartridge model first (D-17/D-29 family) |  | A newcomer plugs the cartridge into ahab on a blank-slate machine, follows ONLY its README, stands up a working site + agent tool layer, and produces clean vagrant evidence — without asking a human |
|  |  | **PARKED BY DESIGN — must NOT ship early** (operator ruling: ships only after the full procedure has actually run correctly, in order, with M0–M6 evidence, documented (M7) and repeatable (law 0 vagrant proof); the tool layer rides M6's `make env`) | |

## Blockers (priority order — highest first)

| ID | Blocker | Why it stops progress | Unlock |
|---|---|---|---|
| B-001 | hub .20 UP; ports {22,9090,8043}; **AWX web IS exposed on LAN :8043** — /api/v2/ping GREEN 24.6.2.dev881 (2026-09-11; "not exposed" FALSE) | other hub services still unverified | CONSOLE (B-002 recipe) for ssh-managed hub; then service inventory |
| B-002 | **sager CLOSED 2026-09-10 — unlocked & audited** (root-pasted `authorized_keys` + restorecon; `ansible_user`+`service_id` LIVE, hostname-probed) — **hub (asus-llm) still unmanaged** | was: dev leg + hub recovery blocked; hub leg remains | CONSOLE on hub only: inject `keys/service_id.pub` for ansible_user; proven recipe: `tee -a ~/.ssh/authorized_keys` + 700/600 + `restorecon` (see D-23) |
| B-006 | no vault password on laptop; **none on sager either** — and `/nas` there is a local dir, NOT the NFS mount (D-02 class, conformance audit F4) | vaulted runtime verify only where /nas is truly mounted | fix D-02 (real NFS mount), then place/resolve vault per D-06 canonical path |
| B-007 | pi fleet **ping-REACHABLE 2026-09-11** (arm1/arm2/armdev/rpi5-01/rpi5-02 all UP from sager); identity/health/voter-role still unverified | voter node for lattice unknown | ssh+hostname probe per fleet-key pass (B-002 recipe) |
| B-008 | 9 stashes LOCATED 2026-09-10 — all on the **laptop** (dated 2026-08-11→2026-09-01, mostly `WIP on test` commits, one real: "local drift: opencode.json.j2"); d701's student-safety stash preserved to origin (`shelve/student-safety-law-20260819`); sager swept CLEAN (0 stashes) | hidden drift vs branches | PM decision per stash: the eight `test`-base WIPs are likely discardable; "opencode.json.j2 drift" + 2026-09-01 trio need review before drop |
| B-009 | d701 /etc/hosts stale (aliases + non-canonical name) | naming law violation; LE/cname scheme depends on it | base-role hostname enforcement after DNS push |
| B-011 | ~~ahab's non-commercial license conflicts with dogfood law's "fully open source"~~ **RESOLVED / DECIDED (operator 2026-10-09): ahab is Apache-2.0** — the `LICENSE` file on disk is verbatim Apache-2.0 and is the source of truth; README, START_HERE, SPEC, ABOUT, BLUEPRINT corrected the same day | was: blocked M1 + any public adoption | **PM rationale adopted as the reason**: PM recommends Apache-2.0 for the patent grant (over MIT) — operator ratified; no further unlock needed |
| B-013 | ~~undecided~~ **DECIDED (PM 2026-09-11): canonical = `ahab-config`/`ahab-inventory`** (matches fleet naming law); all wiring (AWX Projects, `repo-git`, submodule URLs) targets `ahab-*` only | was: cannot point AWX Projects / `repo-git` / submodule URLs anywhere until "the one repo" is fixed | twins → lossless GitHub archive + README redirect once gh auth exists on this node (absent on sager); residual work tracked in D-16 |
| B-014 | **premise flipped 2026-09-11: endpoint IS LIVE** at `https://10.200.10.20:8043` (ping 200) — but uncodified (D-20), `awx.dundore.net` still NXDOMAIN, no ingress, no kuma monitor, tokens unverified (shell-history ones stay burned) | webhook legs now BUILDABLE, not yet wired; controller without monitor/kuma does not exist (law 2) | codified bring-up (D-20): pin version, traefik+dnscontrol record, fresh vault-stored token, kuma monitor; M6 "blocked" framing can relax to "endpoint live, wiring pending" |
| B-015 | no trunk protection enforced on any repo; direct pushes to `prod` are possible and HAVE happened (conflict markers on homelab `prod`, `6b15085`) | law 7 Tier A is advisory until a forge refuses bad merges | GitHub branch protection on `prod`/`dev` estate-wide (needs gh auth on sager, or do from laptop); Gitea inherits at init |
| B-016 | ~~trunk still YAML-invalid~~ **PREMISE RETIRED 2026-09-14 by live measurement**: the forge now CREATES runs on prod pushes/PRs (17 `Ansible CI Gate` runs observed queued — workflow parses + triggers fine); the `1e2d8f9` branch is obsolete against today's trunk. Sole remaining defect = **zero runners**: jobs demand `[self-hosted, homelab, linux]`, none registered → queue-only gate, dead (see D-80) | Tier-A gate provably inert until a runner answers those labels | |
|  |  |  | runner placement (D-80, operator decision) + deploy unit; branch protection (B-015) rides |
| B-017 | **Vagrant gate cannot run on sager (D-25).** Lab-net NAT/forward rules absent and unowned by code; also a second, still-unfixed Tier-A defect found 2026-09-11: `ci.yml` triggers on `dev`, but this repo's trunk pair on the forge is `prod`+`development` — and job 2 keys off `refs/heads/development`, so the health job can never fire | M0 round 2 + every future L4 gate is blocked; the Tier-A gate is inert for TWO independent reasons | |
|  |  |  | **2026-09-11 operator directive received → PM narrow-rules posture ADOPTED** (see D-25); role + converge + `make lab-up` green dispatched to builder; ci.yml trunk-ref fix stays in the B-016 PR thread |

## Audit queue (next spark-auditor runs)
1. ~~M0 vagrant gate~~ DONE 2026-09-11: PASS (scoped; dynamic claims transcript-only) → docs/audits/2026-09-11-queue12.md
2. ~~Inventory/DNS flip pair~~ DONE 2026-09-11: flip triangle PASS; naming-law check FAIL → D-21/D-22 filed → docs/audits/2026-09-11-queue12.md
3. homelab dev-branch commits `143f265`/`9f60777` fitness for cherry-pick
4. Split-contract lint (M6 seed): no org-specific values in ahab; no inventory/creds in content-tier repos
5. M0 UX pass (hospitality law): status page + alert copy + BOOTSTRAP.md tone reviewed against ui-ux.md by spark-auditor
6. GitOps-law conformance: PR-gate CI (yamllint+ansible-lint+syntax+`--check`), AWX Project/Job-Template/drift-schedule wiring, secret-scan clean (D-19), canonical-repo wiring post-D-16
7. ~~GitHub CI gate integrity~~ **DONE 2026-09-11**: gate FAIL verdict + YAML root cause → docs/audits/2026-09-11-queue7-ci-gate.md + BLUEPRINT conformance → docs/audits/2026-09-11-blueprint-conformance.md
8. M0 vagrant gate ROUND 2 — **ran 2026-09-12 via the ZOMBIE dispatch** (operator-cancelled but kept running — 2nd incident of class, see D-46 measurement) and died at `lab-up`; evidence `gate-m0-694faff/tests/evidence/m0-gate-round2-2026-09-12/`. Re-run is now gated on **D-46 correction legs (a)+(b)** — the posture that ran is superseded (operator objection 2026-09-12). L3 integrity leg **DONE**
   2026-09-11: `make preview` via container = 0 corrections, authoritative NS == code → D-24 downgraded to cache artifact (auditor to confirm; also confirm the audit-method fix: dig authoritative NS, never a caching resolver)
9. Cold-start/entrypoint conformance (plan `…_b618`): README-vs-reality defects in both repos — `bin/pipeline-run` cited but absent, `secrets/vault.yml` claimed tracked but `secrets/` absent, `ahab/README.md` never links BLUEPRINT.md and recommends a nonexistent `make ui`, dead `RELEASE_NOTES_v0.1.1.md` badge link, README §5 CI prose ≠ `ci.yml`. Auditor to re-run the cold-start pass after the
   wave-2 rewrite
   2026-10-22: **partial audit ran — verdict ADVISORY, no blocking defects** (targeted pass on the ahab make/doc surface, not a full cold-start re-run). Measured: `make help` advertises 39 targets and 39 exist (`comm` empty in both directions); `timeout 8 make -n safety-check` exit 0; all 22 README relative links resolve, incl. the labeled sibling-repo `../dundore-homelab/docs/mcp-channels.md`; `grep -n '^ui:' Makefile` and `git log -S'^ui:' -- Makefile` both empty — the repo never had a `ui` target; `docs/UI-UX.md` diff is exactly one added sentence. Accepted residuals: two bare fenced `make ui` lines at `docs/archive/2026-09/README-ROOT.md:109,438` under a banner that already names `make ui` as never-a-target; `SHOW_SECTION` expands empty (pre-existing, D-18: `Makefile.common` removed, helpers are no-ops); bare `make` resolves to `checkpoint` and fails without `MSG` (pre-existing, `.DEFAULT_GOAL` deliberately untouched). **Still open, not covered by this pass:** the sibling-repo legs (`bin/pipeline-run` cited-but-absent, `secrets/vault.yml` claim — homelab side, not inspected here), README §5 CI prose vs `ci.yml`, and the full cold-start pass after the wave-2 rewrite.
10. New `Makefile` command surface (homelab ~~14~~ **16** targets — count re-verified 2026-09-11 by `make help`, F-HL23; + dnscontrol 3): lint-gate faithfulness to `ci.yml`, no weakened assertions, `lab-reap` CONFIRM gate, no `push` target by design. Evidence: homelab `tests/evidence/command-surface-2026-09-11.md`
11. **rot-scan v1 (V1–V3)** review once built — do a verifier's own job first: plant a dead reference and a fake branch trigger, require non-zero exit, then require zero on a genuinely clean tree (D-33; design `dundore-homelab/docs/audits/refactor-drift-2026-09-11/FEEDBACK-LOOP.md`)
12. Refactor-prep drift sweep **DONE 2026-09-11** (7 finding files, 129 findings, 9 repos) → index `dundore-homelab/docs/audits/refactor-drift-2026-09-11/00-index.md`; the sweep audited *content*, so the register rows it produced (D-29…D-33) still need their own fix→vagrant-gate→audit loop; queue items 4/5/6 are the natural consumers of its findings
13. **M7 wave review** (opened 2026-09-11) — once doc-surface inventory + wave 1 land: three-pillar + 8th-grade bar on the refactored doc set (folds queue 5's ui-ux pass in); plus test-of-the-test — plant a dead link and a fake command citation, require the doc verifier to exit non-zero, then zero on a clean tree
14. **24h uncodified-changes audit** (opened 2026-09-12, operator directive "review all changes in the past 24 hours") — independently verify A1–A7 + B3 of `dundore-homelab/docs/audits/2026-09-12-uncodified-24h.md`: D-47 IP-literals table (12 sites, re-grep), zombie-dispatch evidence chain (cancelled task mutated host nft state — verify logs + VM + ruleset triangulation), boot persistence of the
    live lab-net rules (or absence), `/etc/sysctl.d/99-ahab-lab.conf` role-ownership (B3), concurrent-writer tree disposition (A4), AWX account + credential-location risks (A5), Sentry receipt-only status (A6), lab VM inventory (A7); verdict into that same folder. Cited by D-46/D-47 — a cited queue item must exist (D-38 dangling-reference lesson; this row was created same pass as its citations)
15. **Law-12 doctrine-alignment sweep + archive (operator directive 2026-09-12)** — review EVERY human-facing doc across the estate (ahab + all site modules) and archive anything not aligned to the law-12 design philosophy: an 8th-grader's one-step-at-a-time path from scratch to a working DevOps homelab, described AND tested as you go, all truth in code, feedback built into the network, documented
    for the human, with the NetBox(desired)↔Kuma(current) delta as the organizing loop. Non-aligned docs (prose status with no monitor, aspirational commands, org values in machinery, dead references, walls-of-prose that blow a model's context) → `docs/archive/2026-09/` with a redirect banner. Runs under M7 wave machinery; PM announces before each cut so concurrent writers aren't mid-edit on an
    archived file.
16. ~~MCP channels from fleet table~~ **DONE 2026-09-12 — Unit A AUDIT PASS** (fail→fix→re-audit cycle: check-12 fleet identities → REFERENCE §1 verbatim; kuma entries switched from npx stub to `python3 mcp/uptime_kuma/server.py` per D-48 coordination; PM fixture ripple-fix `machine: dev` on re-run) → verdict `dundore-homelab/tests/evidence/mcp-channels-audit-2026-09-12.md`. **Unit B** (netbox in
    lab monolith + lab-kuma monitor on it, proven LIVE via `make lab-up`) remains gated on D-46(a)(b)/B-017. — original brief: (plan `feature_render-mcp-channels-from-fleet-table_20260912_8093`; row created 2026-09-12 in the same pass as its D-37 citation — D-38 dangling-reference lesson: an earlier PM summary cited this row before it existed, corrected here) — spark-auditor re-runs Unit A's 9
    acceptance checks fresh in `/home/wdundore/git/dundore-homelab`: syntax-check; render to /tmp + `python3 -m json.tool`; `{file:` cred-indirection count ≥3; mock fixture OVERRIDES table rows (`grep netbox-mock:8000` in mock-render ≥1, in table-render ==0); zero IPv4/org literals in `roles/mcp_channels/`; probe (`MCP_CONFIG=/tmp/…/mcp-generated.json make mcp-probe`) shows uptime-kuma-dundore LIVE +
    netbox NO-ENDPOINT + non-zero exit (make exits 2 on failed recipe — that satisfies the non-zero contract, do NOT expect rc 1); `make definitely-not-a-target-zz` rc 2; `git status` ownership-clean (note: `roles/base` dirty = pre-existing other writer, NOT this unit). Plus test-of-the-test: hand-make a tiny generated-config in /tmp with one deliberately dead URL → probe must verdict NO-ENDPOINT and
    exit non-zero. Plus hospitality/8th-grade read of `docs/mcp-channels.md` (bootstrap order lab-up→mcp-config→mcp-probe→OPENCODE_CONFIG; Kuma agent-user one-time ceremony; multi-site plug-in; trust-LIVE-not-config). File verdict `dundore-homelab/tests/evidence/mcp-channels-audit-2026-09-12.md`. Unit B (netbox in lab monolith + kuma monitor on it) NOT in scope — gated on D-46(a)(b)/B-017.
17. **2026-09-14 test-pass verification (D-74/D-75/D-76)** — when the fix units land: re-run the lab-gate acceptance on a genuinely blank box (`lab-destroy` must now work non-interactive — verifier's own test-of-the-test), require `lab-negative` inner exit **3** (not 1) against a provisioned box, re-run the 5 FAIL-CODE playbooks expecting FAIL-CODE→PASS/BLOCKED conversions with no new failures,
    re-grep mcp allowlist == fleet.yml service rows, and confirm `ansible-inventory --graph ruckus_master` + `make mcp-config` render the ruckus row. Evidence dirs already filed: homelab `tests/evidence/{lab-gate,playbook-test,ruckus-registration}-2026-09-14/`. (Numbering note: this item is **queue 25** in the global sequence — `feature/m1-plug-in-socket` carries queues 17–24; it sits at 17 in this
    prod copy only because those rows are unmerged; at that merge renumber to 25. Same collision-avoidance rule kept D-numbers at D-74+.)
18. **Prerequisite-and-transport sweep (D-79 — operator directive 2026-09-14: "look for this type of violation in all of our codebases").** Sweep EVERY repo's tooling surface on trunk — dundore-homelab (Vagrantfile + `make lab-*`/gate scripts), aitora, geekend, template, dundore-dnscontrol container gate, ahab (`Makefile`, `check-prerequisites`, `scripts/`) — for the class *"a prerequisite or a
    file-transport mechanism lives in tooling/folklore instead of converged code"*. Per repo, report:
   **(S1) synced-folder census** — every `config.vm.synced_folder` AND the implicit default (absent line = still synced, provider-default type on libvirt = NFS); classify type ∈ {nfs, rsync, 9p/virtiofs, disabled+ansible-owned}; `nfs`/unset-on-libvirt ⇒ FINDING (silently requires host NFS server, `/etc/exports` write, firewall passage, kernel nfsd versions).
   **(S2) host mutation by tooling** — any provisioner/Makefile/script step that sudo-mutates host state mid-run (exports, sysctl, firewall, services) or asserts host environment (running ssh-agent / `SSH_AUTH_SOCK`, hand-generated keypairs, host daemons) without a role or a loud `check-prerequisites` that names the fix.
   **(S3) dirty-tree provisioning** — does the gate read the working tree (`/vagrant` mounts, `local` playbooks on synced paths)? Then its output is NOT commit-converged proof (law 6) — FINDING unless the runner pins/asserts HEAD-clean and the evidence names the commit.
   **(S4) blank-slate verdict (the law-0 number)** — from docs + code alone, list the exact host commands a human must hand-run before the gate can pass on a fresh machine; the list must be EMPTY — anything else is the finding, itemized with severity.
   **Test-of-the-test (queue-11 rule):** plant one NFS-typed `synced_folder` in a scratch clone → sweep must flag it; convert to `disabled: true` + synchronize transport → sweep must exit zero. A sweep that cannot catch the planted violation is itself defective.
   Deliver one verdict table (repo × S1–S4) to `evidence/`, cross-file fix into D-15/D-57 (Vagrantfile unification) so transport is fixed ONCE, and list remediation units per repo. (Global number **26** — renumber at `feature/m1-plug-in-socket` merge, same convention as item 17/25.)
   **RUN 2026-09-14 — spark-auditor 6/6 acceptance checks PASS**, test-of-the-test proven BOTH directions (planted NFS → sweep exit 1 naming file:line; `disabled: true` conversion → exit 0; sweep's own mid-run S3 over-count defect self-caught and regression-checked). Verdict `evidence/d79-transport-sweep-2026-09-14.md` (uncommitted at filing; PM review accepted). Result: 4/6 repos carry the class;
     the correct primitive ALREADY exists in tier 1 (`ahab/Vagrantfile:60` `disabled: true` + `:63` rsync) — modules must consume it via D-15/D-57 unification, not reinvent it. Open question left by auditor: dnscontrol `push.sh` S3 counts as FINDING though push is operator-gated by design — PM ruling rides the remediation-unit brief.

## Session lessons — LE-on-prod 2026-09-23 (appended, operator request)

- **D-12 delta**: code home created in `dundore-homelab` — `roles/traefik/templates/traefik.yml.j2` (no `api.insecure`) + `edge-routers.yml.j2` + edge task + `host_vars/d701.yml` `traefik_edge_hosts=[dundore.net, www.dundore.net, prod.dundore.net]`. Prod live `traefik.yml` DID have `dnsChallenge`; stale `acme.json` moved to `/root/acme.json.stale-20260923` on d701.
- **NEW DEFECT FOUND+FIXED (pattern lesson)**: `roles/traefik` `set_fact` built env by string-interpolating a dict then appending literal `|combine({...})` text → `docker_container` "argument 'env' is of type str... unable to evaluate string as dictionary". Law: build dicts with dict-typed `set_fact` / lazy vars; string-interpolated Jinja filters ship as literal text.
- **Operator directive supersedes W-03**: prod (d701) serves public names; zone PUSHED www CNAME dev→prod (`dundore-dnscontrol` 880fe9d, verified @dns1/@dns2, 2 rounds). Any doc saying www→dev is stale.
- **NAT chain**: 162.192.61.105 drops ALL TCP today (08-21 evidence had 80/443 forwarded → W-05 dynamic-IP/gateway-change risk realized). Chain AT&T 192.168.1.254 (ARRIS NVG UI `/cgi-bin/index.ha`) → Ruckus master WAN 192.168.1.95 / LAN 10.200.1.1 → inside. Ruckus master is UNLEASHED (`login.jsp` "Unleashed Login", `ruckus_oem.css` v7.238) — not SmartZone. Public serving needs 80/443 forwards on BOTH (creds: operator). DNS-01 works without NAT.
- **Switch 10.200.1.5 conflict**: cert `CN=switch,O=HPE,OU=Aruba`; serves ICX-style `/rest/rest/1.0`; REST basic-auth rejected admin+ansible_user with `/nas/secrets/aruba/switch_password` (W-08 creds gap open; verify REST enablement).
- **NetBox backfilled 2026-09-23**: 3→10 devices, 1→10 IPs, 0→4 prefixes (site dundore). NetBox 4.x prefixes attach via `scope_type`/`scope_id` — legacy `site` write silently ignored. `cisco/icx-8200` misattribution kept (`device_count=0`); `ruckus/icx-8200` created.
- **Prod key custody 2026-09-23**: ONLY working login `wdundore@d701` + `~/.ssh/fleet/service_id` (sudo NOPASSWD); `ansible_user`/root denied. AWX dispatch broken since 09-20 → direct ansible from dev (`arm_fleet` precedent).
- **Agent-fleet process**: writer work → scribe/gx10-6ca0, audit → oracle/gx10-741d (machinist pin wrongly lands on auditor box); work orders need timeout discipline + idempotent STEP-0 state checks (two workers died to 300s idle mid-write).
