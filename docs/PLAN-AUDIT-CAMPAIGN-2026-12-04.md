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
   helpdesk CLI, cross-machine intercom).
2. NetBox desired-state pass for the campaign's in-scope services (needs API
   token or GitOps Engineer on d701).
3. First audit round: Auditor at `README.md` square 1 on the target repo
   (repo to be named by operator; not yet fixed in this plan).