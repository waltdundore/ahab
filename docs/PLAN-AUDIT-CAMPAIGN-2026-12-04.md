<!-- STATUS: active · OPENED: 2026-12-04 · WINDOW: until Claude counsel returns Sun 2026-12-07 18:00 local -->

# Audit Campaign Plan — 2026-12-04

Coordination plan for the three-harness audit campaign run while the Claude
counsel channel is down (until Sunday 18:00). This doc is the plan's single
home; live facts (service up/down, inventory rows, ticket state) are read from
the live channels named in §2, never copied here — see [AGENTS.md](../AGENTS.md)
Delta law (law 12).

## 1. Roster

| Role | Harness / host | Model binding | Writes |
|---|---|---|---|
| PM | `admins-macbook-pro` pi harness | `gx10-6ca0` | plan docs on `dev`, NetBox desired state, tickets |
| Auditor | `d701` pi harness | `admins-macbook-pro` model | helpdesk tickets only (never fixes) |
| GitOps Engineer | `d701` pi harness | `gx10-741d` model | infra changes, `dev`→`prod` promotion, ticket closure |
| Relay worker (support) | bently's loaner, `10.2.9.49` (Ollama) | `qwen4-35b-q8:latest` via curl | **none — query only, no credentials** |

Loaner notes: it sits on the wcss LAN (`10.2.9.0/24`), is **not** on tailscale,
and is reachable from `admins-macbook-pro` and the `gx10-*` units locally only —
`d701`, `dev`, `hub`, and `wcss-hp` cannot reach it. It is used as a plain
OpenAI-compatible HTTP endpoint (`http://10.2.9.49:11434/v1`) from the PM box:
draft review, digestion, and cross-checks. If a d701 harness ever needs it
directly, that is a tailscale **subnet router** case (advertise `10.2.9.0/24`
from `admins-macbook-pro`), not an exit node.

## 2. State model (the campaign in three lines)

- **NetBox** (`netbox.dundore.net`) = **desired state** — what we decided
  should exist and how. Only the GitOps Engineer writes it, only PM-approved
  changes.
- **Uptime Kuma** (`uptime.dundore.net`) = **actual state**, as far as we
  chose to measure it. Every monitor marks something once decided important
  enough to watch; a down monitor is a confirmed-bad actual state.
- **Delta** between the two — plus anything the Auditor proves broken — becomes
  a helpdesk ticket (`helpdesk.dundore.net`). Tickets are the only durable
  output; everything else is working memory.

## 3. GitOps rules (binding on all three roles)

- Never overwrite dirty local changes or force-checkout over uncommitted work.
  Always `git fetch --all --prune` first; preserve diverging local commits on a
  named `backup/...` branch; merge explicitly (`git merge --no-ff`) or
  fast-forward only (`git pull --ff-only`).
- **PM** updates plan docs and NetBox desired state; pushes to `dev` or feature
  branches off `dev`; assigns tickets.
- **Auditor** checks out target commits cleanly (`git checkout --detach <sha>`);
  tickets cite the exact commit SHA.
- **GitOps Engineer** pulls/merges `dev`, applies/verifies infra changes,
  promotes verified commits to `prod`, updates/closes assigned tickets.

## 4. Message envelope (every tailscale pi-agent message about code or state)

```
TO: <role or session@machine>
REPO: <repo>
REF: <branch> @ <exact-sha>
ACTION: <BRANCH_PUSHED | AUDIT_FINDING | DELTA_FOUND | PROMOTED | ...>
TICKET: <helpdesk.dundore.net id, or NONE>
NEXT_CMD: <complete command line — never abbreviated>
```

## 5. Ticket format (helpdesk.dundore.net)

Every ticket: **Title** (concise issue or delta) · **Assignee** (exact reader:
`gitops-engineer` | `auditor` | `pm` — never unassigned) · **Source**
(`auditor-test` | `netbox-vs-kuma-delta` | `pm-plan`) · **Desired State
(NetBox)** (exact expected row/config) · **Actual State (Uptime Kuma / test
output)** (exact observed output) · **Full Fix Commands** (complete,
copy-pasteable: explicit paths, flags, hosts, arguments — to diagnose, apply,
and verify; `...` and shorthand are forbidden).

## 6. Role protocols

**Auditor:** start at `README.md` square 1; work the squares in order; run
every claimed command/workflow repeatedly (anything flaky judged at least
twice); record works/fails; file a ticket per defect with exact SHA, observed
output, expected output, full fix commands, assigned reader. Fixes nothing.
Send PM a periodic progress summary (squares done/open, tickets by severity).

**GitOps Engineer:** keep desired and actual honest: compare NetBox against
Uptime Kuma and direct checks; every delta → ticket with full remediation;
execute PM-approved changes; promote verified `dev` commits to `prod`; close
tickets with the verification command that proved the fix. Send PM a daily
digest (deltas, tickets, NetBox changes, monitors added/removed).

## 7. Transport status (measured 2026-12-04, PM box)

| Channel | State |
|---|---|
| tailscale peers (`d701`, `gx10-6ca0`, `gx10-741d`, `arm2`, …) | up |
| `helpdesk.dundore.net` | HTTP 200 |
| `netbox.dundore.net` / `uptime.dundore.net` | HTTP 302 (serving; API needs token) |
| loaner `10.2.9.49:11434` via curl | OK (chat completion verified) |
| ssh `admins-macbook-pro` → `d701` / `arm2` | **BLOCKED** — all local keys refused; 1Password agent key fails at signing |
| cross-machine pi-intercom (`name@d701`) | blocked by the ssh row above |
| NetBox / Kuma API tokens on PM box | not present (`/nas` not mounted here) |

Consequence until transport is restored: tickets and briefs move by manual
paste or git-committed docs; the loaner relay covers analysis work that needs
no credentials.

## 8. Open items

1. Restore ssh identity from `admins-macbook-pro` to estate hosts (unblock
   helpdesk CLI, cross-machine intercom). Operator action: add
   `~/.ssh/agent_d701_ed25519.pub` (PM box) to
   `wdundore@d701:~/.ssh/authorized_keys` and
   `ansible_user@arm2:~/.ssh/authorized_keys`, or repair the 1Password agent
   (key lists, signing fails).
2. NetBox desired-state pass for the campaign's in-scope services (needs API
   token or GitOps Engineer on d701).
3. First audit round: Auditor at `README.md` square 1 on the target repo
   (repo to be named by operator; not yet fixed in this plan).

## 9. Decisions (operator-approved 2026-12-04)

- **D-C1 — git is the log.** Any state change or decision not committed (plan
  doc) or ticketed (helpdesk) is uncommitted and non-actionable. A decision
  that exists only in one harness's context does not exist.
- **D-C2 — failover by promotion.** If the PM harness is silent past its
  reporting deadline, the d701 GitOps harness assumes PM duties by reading
  only committed state (this doc + open tickets) — the most-up-to-date log
  wins. No side-channel decisions during failover. PM retro-audits the
  failover period on return.
- **D-C3 — no exit nodes.** Exit nodes route public internet traffic, which
  nothing in this campaign lacks. If d701 harnesses ever need the loaner
  directly, the correct tool is a tailscale **subnet router** on
  `admins-macbook-pro` advertising `10.2.9.0/24`. Not doing it now: the PM
  box relays loaner queries over curl.
- **D-C4 — no consensus daemon.** No Raft implementation, no etcd, no new
  service. Git + helpdesk already provide the ordered, replicated,
  crash-recoverable decision history this scale needs (§3, §5, D-C1/C2 are
  the pattern; the protocol is the plumbing we already run).

## 10. Coordination rules — first principles

The four available compute endpoints (providers `gx10-6ca0`, `gx10-741d`,
`admins-macbook-pro`, and loaner `10.2.9.49`) serve the same 35B-class model.
Capability therefore differentiates nothing; **hosts, credentials, and network
position do.** Every rule below follows from that.

- **R1 — one ledger per fact class, no duplicates.** Decisions and work items
  → helpdesk tickets. Code and plan state → git. Desired state → NetBox.
  Actual state → Uptime Kuma. A fact written in two places is a fact that
  will be wrong in one of them.
- **R2 — role = host, one writer per role.** PM (`gx10-6ca0` /
  `admins-macbook-pro`): plan docs on `dev`, assignments, approvals. Auditor
  (`admins-macbook-pro` model / `d701`): read-only on the project, sole
  writer of audit tickets, fixes nothing. GitOps (`gx10-741d` / `d701`): sole
  writer of infra, NetBox, and `prod`. Separation is proven by host, never by
  model name.
- **R3 — loaner is a stateless analyst.** No credentials, no write access,
  reachable only from `admins-macbook-pro`/`gx10-*`. Feed it raw bulk input
  (full README, logs, BLUEPRINT excerpts); take back digests, drafts, and
  reviews. Its job is to keep raw text off the context of credentialed hosts.
- **R4 — envelope or it didn't happen.** Every cross-harness message about
  code or state carries `TO / REPO / REF / ACTION / TICKET / NEXT_CMD`
  (§4) with a complete, unabbreviated `NEXT_CMD`.
- **R5 — verify before commit.** No writer's work reaches `prod`, closes a
  ticket, or updates NetBox without an independent read by a different host
  (auditor for audit claims; PM for plan/assignment changes). This is the
  crash-fault-vs-bad-plan boundary: ordered replication does not make a plan
  correct.
- **R6 — cheapest sufficient compute.** Bulk reading and summarizing →
  loaner. Reasoning and tool work → the `gx10-*` hosts. PM holds decisions
  and assignments only, never raw logs.
- **R7 — monitor-down is automatic intake.** Any Kuma monitor DOWN beyond its
  retry window is a confirmed delta: file the ticket (Source
  `netbox-vs-kuma-delta`, assignee `gitops-engineer`) without waiting for a
  human to notice.

### The three loops (all actions reduce to these)

```
Auditor loop   read square → run every claimed command, repeat flaky ones
               → ticket each defect (SHA + observed + expected + full fix
               cmds + assignee) → next square → progress digest to PM

GitOps loop    fetch dev → read assigned tickets → apply fix with the
               ticket's own commands → verify with the ticket's verification
               command → promote dev→prod → close ticket with proof →
               daily digest to PM (deltas, NetBox changes, monitors)

PM loop        read tickets + Kuma deltas → update plan doc on dev →
               assign/close tickets → loaner digests bulk reads →
               approve/reject GitOps proposals → report to operator
```

Failure handling: any loop whose peer is silent past deadline executes D-C2
(promotion) or files a blocker ticket — never waits silently, never invents
state.

## 11. Ticket state machine and decision quorum (operator-specified 2026-12-04)

Tickets are assigned by **agent type**, and the type defines the lane:

```
OPEN ─assign type─┬─ auditor ──→ test → evidence note → CLOSE
                  │                └→ reassign (needs more info / planning)
                  ├─ gitops-engineer → implement → verify with the ticket's
                  │                      own commands → CLOSE with proof
                  └─ planning ──→ VOTE PHASE: voters reply in parallel with
                                   VOTE envelopes → quorum counted →
                                   decision note → assign executor
                                   └→ quorum absent/tied → NEEDS_OPERATOR
                                        (operator or Gemini channel decides)
```

- **VOTE envelope** (every planning vote, one note per voter):
  `VOTE: <option> | FROM: <agent@host> | CONF: <0-1> | WHY: <one line> |
  NEXT_CMD: <complete command>`
- **Quorum rule:** decision commits at majority of votes cast (min 3 voters;
  fewer available → all available). Tie, or votes below quorum after one
  round → `NEEDS_OPERATOR`; the operator (optionally via Gemini) decides and
  the decision note closes the vote. Indecision surfaces as NEEDS_OPERATOR,
  never as a confident guess.
- **Why quorum beats solo thinking:** parallel short votes cost ~20–40 s
  total (measured endpoint latency), aggregation is deterministic, and a
  hallucinated plan gets outvoted instead of committed. One model thinking
  alone is the slowest and least reliable path available.
- **Vote transport:** credentialed harnesses post internal notes. The loaner
  has no credentials — it votes through the PM's curl relay and the PM scribes
  its ballot with `FROM` attribution. Attribution lives in the envelope, not
  the helpdesk account, until per-harness helpdesk identities exist.
- **Interim identity:** one helpdesk service account posts for all agents;
  the envelope `FROM` field is the author of record.

### Operator update cadence (how the operator stays informed)

1. **The operator is the quorum chair.** Planning tickets arrive with votes
   counted, or flagged `NEEDS_OPERATOR` — the only mandatory decision point.
2. **The queue is the status board.** Every work item is a ticket with the
   §4 envelope in its body; no parallel reporting channel.
3. **Daily digest ticket** (and git commit): deltas found, tickets closed,
   promotions, blockers, vote outcomes.
4. **Immediate escalation ticket** for: operator-only actions (credentials,
   console), D-C2 promotion events, and any BLOCK.
5. **Heartbeat:** PM posts a heartbeat note daily; stale >24 h ⇒ PM assumed
   down ⇒ D-C2 promotion fires.