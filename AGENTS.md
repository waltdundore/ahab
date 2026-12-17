# AGENTS.md — the model-context contract

For AI agents and models operating this repo (and its sibling site repos).
Humans: you can skim this; it's mostly here so machines behave themselves.

**Cold start.** ahab is the **tier-1 control repo** of a 3-tier homelab program: program
authority, the module system's intent, gate scripts, and Makefile/CI templates (README
holds the one-paragraph story; BLUEPRINT.md holds program state). Verify a change with
`make test` — the local subset of CI; `make help` derives the full target list.
Warning: bare `make` is **not** a no-op — the default goal is `checkpoint`
(`docs/development/Makefile.safety`), which `git add -A`s, commits, and tags the whole
tree. Always name a target.

**The one idea that makes this work:** *human docs and machine context are kept
apart on purpose.* Prose holds the **map, the why, the feeling, the judgment**.
Everything that **changes minute to minute** — fleet state, service health,
traces, file contents, library APIs — is **fetched live from the MCP channels
below, never copied into a document.** A doc that hard-codes a live fact rots
the moment it's true; a doc that points you at the live source stays true
forever. This split is why the human docs can stay calm and premium instead of
crammed with operational folklore.

## The Delta law (law 12) — binding on every contribution (operator ruling 2026-09-12)

The method in one line: **show an 8th-grader how to get from nothing to a
working DevOps homelab, one step at a time, describing and testing as you go** —
and it is all true because the same code builds everything and the network
reports on itself. Two live channels make that possible; they are the program's
eyes, ears, and mouth, and they have been ignored long enough:

- **NetBox (interim: the fleet table / inventory) = DESIRED state = the
  planner's voice.** Before a machine, address, role, or service changes, it
  has a desired-state row. A change that cannot name its desired-state row is
  a guess — file it, don't build it.
- **Uptime-Kuma = CURRENT state = the auditor's answer.** No document or
  report writes "X is up/down" from memory or a one-off probe: the claim earns
  its place by having a **monitor**; no monitor exists → create it or file the
  unit that does, and link it. A status without a monitor is a rumor.

Docs show the delta being closed: *here is desired, here is current, here is
the one change that moves current toward desired, here is the monitor proving
it moved* — written so both the 8th-grade human and the next model session can
follow it; they read the **same** code, table, and monitors.

**Docs not aligned to this doctrine get archived** (the 2026-09 sweep moved the
first wave to `docs/archive/2026-09/`; the 2026-12-01 estate audit moved the
2025-12 fossils to `docs/archive/2025-12/`). Before you write or edit any doc, ask: does it teach the next step, name its desired-state row
and its current-state monitor (or flag the gap honestly), and prove its claims?
If no — fix it or let it be archived. Never silently restore an archived file.

## Where live truth lives (call these, don't recall them)

| Channel | Answer to | Status you must expect |
|---|---|---|
| **fleet-state** | current fleet/machine state, repo/git state, LLM + kuma status | live |
| **uptime-kuma** | "is it up?" — monitors, service health | scaffolded; **fails loudly until M0** lattice is live |
| **netbox** | IPAM + inventory/assets — the overall SSoT | scaffolded; **fails loudly until M3** |
| **sentry** | "why did it throw?" — errors, traces | org exists; DSNs on until services run |
| **filesystem** | the actual committed files (ground truth of *desired* state) | live |
| **context7** | current library/framework docs — never trust memory for API syntax | live |

A channel that errors is **telling you something** (a prerequisite isn't up),
not asking you to work around it. Report it; don't paper over it.

The binding rules for every contribution are in [DEVELOPMENT_RULES.md](DEVELOPMENT_RULES.md) —
the root copy is canonical; the files under `docs/developer/` are pointer-only stubs, not
rules. The stubs deliberately carry no content pins — the old sha256 lines were dropped on
purpose (AUDIT A1, commit cfcf038); do not look for or re-add them.

## Authority order (follow top to bottom)

1. **Live state** → the MCP channels above. Never guess an IP, hostname, port,
   or secret — resolve it, or say "unknown."
2. **Desired state** → the committed code (`filesystem`) + [SPEC.md](SPEC.md).
3. **Program truth** → [BLUEPRINT.md](BLUEPRINT.md): laws, milestones,
   blockers, the D/B registers. The only "what's true / what's next."
4. **Vocabulary** → [docs/GLOSSARY.md](docs/GLOSSARY.md).

**History is not authority.** `docs/archive/2026-09/FROZEN.md` and any file with a date in
its name are append-only history — useful, never true. (The historical examples this line
named, `CONTEXT.md` and `todo.md`, no longer exist in the tree; the law outlives them.)
`docs/PLATFORM.md` is the *product*, not a status.

## Standing rules for agents

- **One question, one home.** Follow the link; don't reconstruct an answer a doc
  already owns. If two docs disagree, the older one is a defect — **file a
  D-row**, don't argue with it.
- **A doc may assert only what a verifier can prove.** If you find prose that
  lies about the tree (a command with no rule, a green badge with no monitor),
  that's drift — register it, fix the doc, move on.
- **Mechanical? It's code, not prose.** If a prerequisite is a step you had to
  *do*, the fix belongs in **Ansible** so the next newcomer never reads about it
  or remembers it. The ideal teaching document is one that deletes itself into a
  role. Docs keep only what code can't carry.
- **Leave breadcrumbs.** When you rename, retire, or restructure a doc, another
  agent may be mid-read on the old page. **Add a redirect banner** pointing to
  the new home — never silently yank a path out from under a reader.
- **Pull first, push small and often.** Shared docs have concurrent writers.
  `git pull --rebase` before writing; commit focused changes with a message that
  says *what/why/evidence*. Over-communicate in the diff.
- **Secrets:** values live in the vault (OpenBao / `/nas/secrets`), only
  *references* in git. Never write a secret value into a file, a prompt, a
  commit, or a log — not even as an example.
  Known open exposure (2026-12): credential-shaped values remain in this repo's
  **public git history** (working tree redacted to `REPLACE_ME_*` tokens on
  docs/steering-2026-12-17); rotation and history rewrite are operator-owned —
  helpdesk #24305. The guard is blind here: `scripts/ci/scan-secrets.sh` skips
  `*.md` and scans only the working tree, never history — a clean scan is weak
  evidence (helpdesk #24429).
- **Credential discipline (D-54 addendum 2026-09-14).** Authenticate ONLY as a
  service account explicitly delegated for agent use (`awx-runner` was the
  pre-retirement name; since the 2026-12-02 AWX retirement the delegated
  account is the d701 orchestrator's runner identity — BLUEPRINT law 6);
  an operator's personal credential is off-limits — never probed, pair-guessed,
  or used, not even read-only. Finding a credential = ledger
  (`inventory/secrets.yml`) → canonical store (OpenBao), never guess-and-probe
  against a live service. One attempt per named pair; on 401 record the receipt
  and stop — no retry roulette. Read values at the call site; they never enter
  argv literals, prompts, files, commits, or logs.
- **Trunk is `prod`/`dev`** (probe `git branch -r`; never assume `main`).

## Work intake and human handoff

Assigned work arrives as **helpdesk tickets** (helpdesk.dundore.net; in a
`../dundore-homelab` checkout, `make helpdesk-tickets` reads the queue). The helpdesk
is the queue — no markdown file is a work queue. (The former estate pointer
`../ahab-config/queue/todo.txt` named a repo that does not exist; removed 2026-12-17.) Work only the human can do leaves the same way: file a ticket
(`make helpdesk-new`, live writes need `HELPDESK_YES=1`) carrying detailed
instructions — what, why, exact commands or URLs, and how to verify. Law:
`../dundore-homelab/AGENTS.md` § work intake — this is a pointer, not a summary.

## Working model (who does what)

The PM plans and delegates; `spark-builder` executes isolated units with a
fully-factored brief; `spark-auditor` grants `AUDITED` — nothing self-certifies.
The full delegation contract lives in
`../dundore-homelab/.opencode/skills/spark-delegation/` (names the pre-`pi` spark-builder/spark-auditor tooling; the role contract still holds).

*New human? Ignore this file and go to [START_HERE.md](START_HERE.md).*
