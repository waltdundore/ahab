# Helpdesk ticket format — dundore estate (canonical, 2026-12-04/05)

Source of truth: the `file-tickets.sh` block pasted by the operator (markers
`claude:*`) and the house style of today's `[AUDIT]`/`[gitops]`/`[PM]`/`[auditor-test]`
tickets. One queue: helpdesk.dundore.net (Zammad 7.3). No tickets/ files, no
todo.md rows, no chat-only asks.

## Title

`<marker-or-lane> <one-line problem statement>`

- Prefix with your lane marker so duplicates are visible in the list:
  `[claude:<slug>]`, `[gitops]`, `[AUDIT <date>]`, `[PM <date>]`, `[auditor-test]`,
  `[walt:<slug>]`, `[todo:<ID>]`, or `<repo>:` for repo-scoped findings.
- State the problem, not the category: "prod/dev trunks diverged — ff-only
  promotion impossible" beats "git issue".
- If it supersedes or duplicates another ticket, say so IN the title:
  `[MERGED into <id>] ...`.

## Body — written for the human who will execute it

Three things, in this order:

1. **What is going on.** 2–6 lines of context: what was observed, where, when,
   by whom, and why it matters (which law/plan rule it breaks). Cite exact
   measurements — command output lines, file:line, counts, dates. No envelope
   headers (TO/REPO/REF); those belong in chat messages between agents, not in
   tickets.
2. **What needs to change.** The decision (yes/no questions numbered) or the
   fix in one or two sentences. If it needs a decision, ask it explicitly.
3. **Exactly how.** Complete, copy-pasteable commands — 2-space indent, full
   paths, no `...`, no shorthand. State which host/account runs each command.
   End with:

   ```
   Verify: <exact command> -> <exact expected output>
   ```

   and, where relevant, a `Not covered:` / risk note stating what this ticket
   deliberately does NOT include.

## Priority — assign at filing time, triage first and foremost

Scale on this instance: **1=low, 2=normal, 3=high** (values 4/5 are rejected by the API,
verified 2026-12-04 — a fourth tier is an operator config change, not a workaround).

- **3 high** — critical infrastructure DOWN or degraded (front door, mail, helpdesk,
  NetBox, Kuma itself); security exposure (world-readable secrets, unauthenticated
  services, NOPASSWD violations); invalid/expired credentials or tokens that blind a
  lane; anything where agents are working but cannot see actual state.
- **2 normal** — the default: feature branches, tooling fixes, decisions awaiting
  quorum, data drift with a workaround, doc accuracy.
- **1 low** — questions, cosmetic, cleanup/dedup/rename, verified-done rows,
  hardening tasks with no known exposure.

Rules:

1. **Priority = impact × urgency, never effort.** A one-line text fix on a DOWN
   service is P3; a week of feature work on a working service is P2. Effort belongs
   in the body (commands, steps), not in the priority field.
2. File WITH the priority set. Never leave a new ticket at 2 by accident.
3. **Triage before working:** scan the queue by priority_id descending; P3 first,
   always. A P2 sorted above a P3 is a triage bug, not a schedule.
4. When two tickets conflict, the higher priority takes the next work slot.
5. Never re-prioritize closed/merged tickets.

Triage record 2026-12-04 (PM box): 112 non-closed tickets re-prioritized by title
(bodies unreadable via API): 25×P3, 68×P2, 19×P1. Outage ticket 305 raised to P3.

## Filing mechanics (Zammad 7.3 API, from the PM box)

### Agent accounts and what each token can do (measured 2026-12-22)

| Zammad user | id | Token file (PM box) | Measured API rights |
|---|---|---|---|
| claude@dundore.net | 9 | `~/.config/dundore/zammad_claude_api_token` | create tickets; POST notes (`/api/v1/ticket_articles`); close (state 4); read tickets; `users` list |
| walt@dundore.org | 3 | `~/.config/dundore/zammad_api_token` | read tickets/users; POST note REJECTED (403 "Not authorized", measured 2026-12-22) |
| auditor@dundore.net | 11 | (none on PM box) | ticket customer role on audit tickets |
| helpdesk / pm / builder / gitops-engineer | 7/8/6/10 | (none on PM box) | no API token |

- **Agent role + group required for writes.** The API user must hold the
  Agent role and belong to a group; owner assignment to a Customer-role user
  is silently no-oped (measured, ticket #24295). The only group on this
  instance is `Users` (id 1). POST `/api/v1/tickets` REQUIRES `group_id: 1`
  and `customer_id` (else 422).
- States: new=1 open=2 pending reminder=3 closed=4 merged=5 pending close=6.
  The claude token may set 4; state 5 (merged) is rejected — mark duplicates
  with a `[MERGED into <id>]` title and close with state 4.
- **Notes route is `/api/v1/ticket_articles`** (singular, no `s` before
  `Articles`): POST `{ticket_id, subject, body, internal: true,
  send_notification: false}` — works with the claude token (measured 2026-12-22,
  article id 2899 posted and deleted as a probe). GET listing
  `GET /api/v1/ticket_articles?ticket_id=<id>` returns 403 "Token authorization
  failed" for BOTH tokens; `GET /api/v1/ticket_articles/<id>` is authorized
  (404 for a missing id). Read notes via the MCP tool
  (`/mcp`, `get_ticket`) or `scripts/helpdesk_ticket.sh read`.
- Correct an existing ticket by PUT `/api/v1/tickets/<id>`
  with `{"text": "..."}` (replaces body) or `{"title": "..."}`.
- Idempotency: the sanctioned path is `file-tickets.sh` on a host with
  /nas/secrets (`hd() { python3 scripts/helpdesk.py new --marker ... --title ...
  --body @-; }` — every write idempotent on its marker). Direct API filings
  must check the queue for an existing marker/title first.

## Example (abridged from the canonical block)

```
Kuma has 0 notification channels (F6): name the alert target

Every Kuma monitor, including the new "openbao unsealed" and "geekend", alerts
no one.
Decide the target (email address, ntfy topic, Matrix room, ...); the value goes
in OpenBao or /nas/secrets, git carries only the reference. Claude wires it on
the answer.
```