# Rule contradictions & code-elegance opportunities — ahab + dundore-homelab (2026-12-03)

Off-estate code review; every claim carries a path to re-read. Live state was
not probed. Consume per idp/inputs/operator-review-2026-12-03.md §0 (short,
observable tasks; audit → fix → verify as separate rows).

## Operator rulings 2026-12-03 (bind everything below)

R1. **Controller = Jenkins running the Ansible CLI.** The AWX migration lands on
    Jenkins jobs invoking ansible-playbook; inventory comes from NetBox
    (nb_inventory); task verification comes from Uptime-Kuma. This supersedes
    the 2026-12-02 law-6 wording naming the d701 orchestrator / ansible-runner
    as controller — see A0.
R2. **Stale remote branches are approved for cleanup** (A4/G1): delete remotes
    `development`, `dev-reconcile`, `docs-ssot-align-20261001` and the stale
    `production`×4 / `development`×1 safety nets in ONBOARDING N-03, plus local
    `development`, `rescue/*`, `shelve/*` after a reviewed `make branches` run.
R3. **The estate is alpha/test, not production** — it has never been finished
    correctly. Any doc implying production status is the defect (see A6).
R4. **Every section-B row is approved**: PM may mint fix rows without further
    operator sign-off; gates as written below.

## A. Rule contradictions

A0. **The 2026-12-02 law-6 re-base is itself superseded by R1.** The files
    rewritten that day name the d701 orchestrator + ansible-runner as the
    controller: ahab/BLUEPRINT.md (law 6, M6), ahab/SPEC.md §5.5/§6/P7,
    ahab/docs/PLATFORM.md (tool table row "ansible-runner"),
    dundore-homelab/docs/BOOTSTRAP.md step 1, docs/REFERENCE.md (two key-supply
    paragraphs), dundore-dnscontrol/docs/workflow.md, and
    dundore-homelab/idp/idp-PLAN.md line 2. Each needs one dated edit: controller
    = Jenkins + ansible-playbook CLI, inventory = NetBox nb_inventory,
    verification = Uptime-Kuma. Gate: `grep -rn 'ansible-runner\|orchestrator'`
    over those files returns only history/tombstones.

A1. **OPEN-QUESTIONS still rules AWX the runner; law 6 retired it.**
    dundore-homelab/docs/OPEN-QUESTIONS.md:116 ("Q-04 ANSWERED — AWX is the
    runner") and :44 (option A "AWX is the controller (already live)") stand
    unmarked against ahab/BLUEPRINT.md law 6 (AWX retired 2026-12-02). Fix: a
    dated supersession note on Q-04 and the controller option row; answers are
    history, but an unmarked stale answer is a standing rule.
A2. **Current-tense AWX instructions survive in code comments and runbooks:**
    roles/openbao/tasks/initialize.yml:17 ("launch is an AWX Job Template…
    D-54") and roles/tailscale_sidecar/README.md:48 ("or the equivalent AWX job
    template on the hub"). Both direct tomorrow's worker to a dead controller.
    Re-base to the Jenkins + ansible-playbook CLI wording (ruling R1).
A3. **The live idp board carries a stale measured fact.** idp/idp-PLAN.md
    TRUNK paragraph claims "origin/HEAD still points at origin/production";
    measured in this clone 2026-12-03: `origin/HEAD -> origin/prod`. A live
    surface asserting a wrong default is the exact staleness it warns about.
    Re-measure on the control node and correct the line.
A4. **Branch law vs branch state.** docs/ONBOARDING.md:190 declares trunk ∈
    {prod, dev}; the clone carries local `development`,
    `rescue/sager-production-banking`, `shelve/student-safety-law-20260819`,
    and remotes `development`, `dev-reconcile`, `docs-ssot-align-20261001`.
    Queue row G1 already owns enforcement; cleanup is now operator-approved
    (ruling R2). Gate: `git ls-remote --heads origin` lists only prod, dev, and
    actively developed feature branches, and `make branches` exits clean.

A5. **BLUEPRINT layering table describes intent as fact.** ahab/BLUEPRINT.md:324
    says tier-1 ahab holds the core infra roles (docker, traefik, nfs, netbox,
    uptime-kuma, openbao, authentik); ahab/roles/ actually holds only apache,
    chrony, mysql, php — the named roles live in dundore-homelab/roles/.
    BLUEPRINT:435 already tracks the inversion (M1), but the table itself reads
    as current state. Mark the table cells intended-vs-current so a newcomer
    (or an agent) cannot be misrouted.
A6. **Status language is inconsistent across docs — and BRANCHING_STRATEGY.md
    has it right.** Operator ruling R3: the estate is alpha/test, not
    production. The defect therefore inverts: docs and names that imply
    production status ("prod kuma", "d701(prod)", promotion-model phrasing in
    BLUEPRINT/BOOTSTRAP) must carry the alpha/test framing — the hostname
    label prod ≠ a production service. One pass: state the status once in
    BLUEPRINT, point every other doc at it. BRANCHING_STRATEGY.md still needs
    its branch narrative reconciled with the ONBOARDING trunk law (prod/dev).

## B. Elegance / efficiency / repetition

B1. **Kuma monitor convergence is implemented three times:**
    roles/uptime-kuma/tasks/configure_monitors.yml (67 lines),
    roles/uptime_kuma_monitors/tasks/monitors.yml (113),
    roles/monitoring_bootstrap/tasks/main.yml (519, includes its own monitor
    setup). Three code paths to say "this monitor exists" will disagree
    eventually. Fold into one vars-driven role; the others become callers or
    are retired (pairs with D1 in idp/inputs/operator-review-2026-12-03.md).
B2. **Ten roles hand-roll the same HTTP health-wait loop** (ansible.builtin.uri
    + until/retries/delay): authentik, awx_pipeline(×2), jenkins,
    monitoring_bootstrap, netbox, openbao, uptime_kuma_mcp,
    uptime_kuma_monitors, www_dashboard. Extract one shared include
    (url, expected status, retries as params) — one place to fix timeout
    behavior, and every wait reads identically.
B3. **Traefik router labels are declared in five places in three styles**
    (inline in www_public tasks, in netbox/www_dashboard defaults, inside
    authentik's compose template, in uptime-kuma tasks). Standardize one
    vars-driven label block (template or anchor) so router/middleware naming
    and priority rules live once — priority collisions like the Homarr
    shadowing incident (www_public defaults comment) come from exactly this.
B4. **Per-role compose templates plus compose_monolith duplicate service
    definitions** (authentik, uptime_kuma_mcp, compose_monolith each carry a
    docker-compose.yml.j2). One owner per service; the monolith either
    composes the per-role outputs or retires (D1 audit decides).
B5. **roles/chrony is forked verbatim across repos**: ahab/roles/chrony/tasks/
    main.yml and dundore-homelab/roles/chrony/tasks/main.yml are byte-identical
    (54 lines). This is the D-65 copy-rot pattern the estate already outlawed
    for docs — single-home it in ahab, homelab consumes it, delete the copy.
B6. **61 hardcoded estate IPs** sit in roles/, group_vars/ and inventory/
    outside host_vars (grep -rE '10\.200\.10\.|100\.(90|91)\.'); worst in
    www_public, nfs, banking_app, www_dashboard. Queue row G2 owns the cure
    (facts in group_vars); this is its receipt and worklist.
B7. **The homelab Makefile is a 1,313-line monolith** (ahab's is 364 and ahab
    already grew include-aware help, commit b35a623). Split per domain
    (catalog, coord, deploy, audit) into included makefiles and lift the
    generic targets into ahab's Makefile templates where BLUEPRINT:324 says
    that machinery belongs.

B8. **Two roles both create the shared `traefik-public` network** — identical
    task "Create Traefik public docker network" in roles/traefik/tasks/main.yml
    and roles/www_public/tasks/main.yml. A shared resource needs one owner
    (traefik); the other role asserts it exists and fails fast. Two creators
    with drifting options is a silent-conflict factory.
B9. **An app role re-does baseline work**: "Ensure tailscaled is enabled and
    started" appears in roles/fedora-baseline/tasks/tailscale.yml and again in
    roles/helpdesk/tasks/main.yml. helpdesk should depend on the baseline
    (meta/dependencies or play ordering), not re-implement it.
B10. **"Template docker-compose.yml" duplicated** in compose_monolith and
    uptime_kuma_mcp tasks — same mechanism as B4; counts as its receipt.
B11. **systemd daemon-reload runs as inline tasks in three roles**
    (vllm_cluster — which also carries it as a handler plus a "flush handlers
    to force reload" task — banking_app, state_watch). Standard pattern: one
    handler per role, `daemon_reload: true` on the unit task, flush only where
    ordering truly demands it. Three spellings of one reflex is how a missed
    reload hides.

## C. Making the LLM work faster (operator ask 2026-12-03)

C1. **Dispatch independent audits in parallel.** Every B-row scout audit is
    read-only and independent; the PM should launch them as concurrent workers,
    not a serial queue. The one-NOW law governs the queue head, not read-only
    scouts.
C2. **Serve the workers from parallel slots.** The llama.cpp hosts should run
    with continuous batching and enough parallel slots for the 3 workers
    (`--parallel 3`+, and `--cache-reuse` so repeated briefs hit the prompt
    cache). Measure tokens/sec before and after; receipt in a report.
C3. **Cut re-reads, not quality**: briefs already carry the row verbatim —
    enforce DIRECTIONS rule 1 (make context is the whole context) by rejecting
    worker reports that cite surfaces the row never pointed them at.
C4. **Route by thinking need**: non-thinking work (greps, renames, doc edits
    with exact diffs) goes to the fastest model with thinking off; reserve the
    27B auditors for verification. Lower maxTurns on bounded tasks so a lost
    worker fails fast instead of wandering.
C5. **Stop paying for the monolith**: the 1,313-line Makefile (B7) and the
    519-line monitoring_bootstrap role are the largest single files workers
    keep re-reading. The B7/B1 splits are also speed fixes — smaller files are
    cheaper context on every single dispatch.

## How to consume
Each row above is one audit-sized task; fixes follow §0 of
idp/inputs/operator-review-2026-12-03.md (one row per surface, observable
gates, audit → fix → verify under different owners). A-rows are doc edits with
a diff as the gate; B-rows are pre-approved (R4): a scout confirms the receipt,
then one machinist row per extraction, gate = second converge changes nothing,
verified per R1 (Kuma green where a service is touched). C-rows are the PM's
own working rules plus two measurable host changes (C2).
