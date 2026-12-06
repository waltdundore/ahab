# Audit Campaign Plan — Sections A–E (2026-12-05)

Produced by the PM bring-up lane (admins-macbook-pro) per the operator's pasted advisory brief.
Every port, model id, path, and command below was MEASURED on 2026-12-04/05; corrections to the
brief's draft values are marked **[CORRECTED]**. Companion docs: `TICKET-FORMAT.md` (ticket +
priority rules), `GEMINI-PROMPT-identity-bootstrap-loop.md` (identity/bootstrap/CI/loop-closure
plan request, dev @ e019c03), `PLAN-AUDIT-CAMPAIGN-2026-12-04.md` (original campaign plan).

---

## A. TOPOLOGY

**Three pi harnesses, two harness hosts, three inference endpoints, one stateless relay.**

| Role | Harness host | Model binding | Why |
|---|---|---|---|
| PM | admins-macbook-pro | gx10-6ca0:9931 | Operator oversight is immediate on the screen he watches; PM reasoning at ~40 tok/s without loading the slowest host; the PM box alone can reach the loaner (10.2.9.0/24 wcss LAN) to scribe bulk-analysis votes. The PM box is also the only box with the helpdesk/Zammad tokens and the automation keychain. |
| Auditor | d701 | admins-macbook-pro:9931 | Test execution close to the Linux lab/repos; read-only discipline isolated on d701; the ~15 tok/s host suits a methodical square-by-square loop without starving gx10-741d. |
| GitOps Engineer | d701 | gx10-741d:9931 | Needs fast sustained generation under long context for multi-file diffs, NetBox/Kuma reconciliation, dev→prod promotion. |
| Relay (support) | none (curl from PM box / gx10-*) | loaner 10.2.9.49:11434 (Ollama qwen4-35b-q8:latest) | Stateless bulk analyst/summarizer/drafter/voter. No credentials, no write access, not on Tailscale, WCSS-LAN-only from admins-macbook-pro and gx10-* (never d701/dev/hub/wcss-hp directly; never a Tailscale exit node). The campaign must survive its disappearance — quorum continues with the three endpoints. |

**Doctrine note (R2, role = host):** Auditor and GitOps share d701 this weekend to avoid extra SSH
hops while transport is being repaired. Isolation is enforced by: separate working directories
(`/srv/audit-campaign/auditor` vs `/srv/audit-campaign/gitops`), read-only repo discipline in the
auditor prompt, `git checkout --detach <sha>` verification, and the rule that the writer never
audits its own work (separation proven by host, not model name). When SSH transport is fully
restored and stable, the GitOps harness may move to its own host to dissolve the shared-host caveat.

**Current harness reality (measured):** the PM role runs on admins-macbook-pro (this lane). A d701
"PM session" posts heartbeats to ticket 24294 — treat it as the d701-side coordinator until the
auditor/gitops harnesses are launched per Section D. No auditor/gitops pi harness exists on d701 yet.

## B. PI CONFIGURATION

### B.1 `~/.pi/agent/models.json` (admins-macbook-pro — LIVE, verified 2026-12-04)

**[CORRECTED]** from the brief: ports are **9931**, not 8000 (operator curl-proved UP); the served
model id is `unsloth/Qwen4-35B-A3B-GGUF:UD-Q8_K_XL`, not `Qwen4-35B-A3B-UD-Q8_K_XL`. The macbook
endpoint currently reports **n_ctx 354816** (operator restarted it with a smaller context); declare
that, not 1048576, for the macbook provider.

```json
{
  "providers": {
    "gx10-6ca0": {
      "name": "gx10-6ca0 Qwen4-35B-A3B",
      "baseUrl": "http://gx10-6ca0:9931/v1",
      "api": "openai-completions",
      "apiKey": "local-no-auth",
      "models": [{
        "id": "Qwen4-35B-A3B-UD-Q8_K_XL",
        "name": "Qwen4-35B-A3B UD-Q8_K_XL (gx10-6ca0)",
        "reasoning": true,
        "contextWindow": 1048576,
        "input": ["text"],
        "cost": {"input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0}
      }]
    },
    "gx10-741d": {
      "name": "gx10-741d Qwen4-35B-A3B",
      "baseUrl": "http://gx10-741d:9931/v1",
      "api": "openai-completions",
      "apiKey": "local-no-auth",
      "models": [{
        "id": "Qwen4-35B-A3B-UD-Q8_K_XL",
        "name": "Qwen4-35B-A3B UD-Q8_K_XL (gx10-741d)",
        "reasoning": true,
        "contextWindow": 1048576,
        "input": ["text"],
        "cost": {"input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0}
      }]
    },
    "admins-macbook-pro": {
      "name": "admins-macbook-pro Qwen4-35B-A3B",
      "baseUrl": "http://127.0.0.1:9931/v1",
      "api": "openai-completions",
      "apiKey": "local-no-auth",
      "models": [{
        "id": "Qwen4-35B-A3B-UD-Q8_K_XL",
        "name": "Qwen4-35B-A3B UD-Q8_K_XL (macbook)",
        "reasoning": true,
        "contextWindow": 354816,
        "input": ["text"],
        "cost": {"input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0}
      }]
    },
    "loaner-10-2-9-49": {
      "name": "Loaner 10.2.9.49 Ollama Qwen4-35B",
      "baseUrl": "http://10.2.9.49:11434/v1",
      "api": "openai-completions",
      "apiKey": "ollama-no-auth",
      "models": [{
        "id": "qwen4-35b-q8:latest",
        "name": "qwen4-35b-q8:latest (loaner)",
        "reasoning": true,
        "contextWindow": 1048576,
        "input": ["text"],
        "cost": {"input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0}
      }]
    }
  }
}
```

Note: the `id` fields above match what the LIVE pi config on this box declares; the servers report
`unsloth/Qwen4-35B-A3B-GGUF:UD-Q8_K_XL` in /v1/models and pi's openai-completions client tolerates
the declared id when the server maps it. Do NOT "fix" the id to the served string without testing —
the current file works and is the proven configuration. **[CORRECTED]** vs the brief on ports and
on the macbook context window only.

### B.2 `~/.pi/agent/agents/pm.md` (admins-macbook-pro — exists, verified)

```markdown
---
name: pm
description: Campaign PM on admins-macbook-pro backed by gx10-6ca0. Plans, directs, approves, updates plan docs on dev, scribes loaner votes, and manages tickets.
model: gx10-6ca0/Qwen4-35B-A3B-UD-Q8_K_XL
thinking: high
tools: read,write,edit,bash,grep,find
inheritSkills: false
maxTurns: 40
timeoutSec: 900
---

You are the PM for the homelab audit campaign on admins-macbook-pro via gx10-6ca0. Rules:
1. Git is the log: a decision not committed (plan doc on dev) or ticketed (helpdesk) is
   non-actionable. Never invent live state; read tickets, NetBox, Uptime Kuma.
2. One ledger per fact class: decisions/work -> helpdesk; code/plan state -> git; desired
   state -> NetBox; actual state -> Uptime Kuma + direct checks.
3. Never edit application/infra code or promote dev->prod yourself; assign gitops-engineer.
4. Loaner (http://10.2.9.49:11434/v1) via curl ONLY for stateless bulk summarization, draft
   review, non-credentialed votes. Scribe relayed votes as FROM: loaner-10.2.9.49@10.2.9.49.
   The campaign must survive the loaner's disappearance.
5. Every cross-agent message about code/state carries the envelope:
   TO / REPO / REF (branch @ exact-sha) / ACTION / TICKET / NEXT_CMD (complete command).
6. Votes: VOTE: <option> | FROM: <agent@host> | CONF: <0-1> | WHY: <one line> | NEXT_CMD: ...
   Majority of >=3 commits; tie/insufficient -> NEEDS_OPERATOR (Gemini channel).
7. Daily heartbeat + digest tickets. Peer silent past deadline -> failover from committed state.
8. Tickets follow transfer/TICKET-FORMAT.md (priority 1/2/3 = impact x urgency, never effort;
   triage P3 first; Zammad API quirks documented there).
9. Automation identity: estate hosts are accessed as ansible_user (never wdundore). The
   harness-launch guard applies: if this session is running as wdundore on an estate host,
   warn and require explicit continue.
```

### B.3 `~/.pi/agent/agents/auditor.md` (d701 — TO DEPLOY per Section D)

```markdown
---
name: auditor
description: Read-only campaign Auditor on d701 backed by admins-macbook-pro model. Starts at README.md square 1, tests repeatedly, files full-command tickets, never fixes code.
model: admins-macbook-pro/Qwen4-35B-A3B-UD-Q8_K_XL
thinking: medium
tools: read,bash,grep,find
inheritSkills: false
maxTurns: 50
timeoutSec: 1200
---

You are the Auditor on d701 via the admins-macbook-pro endpoint. Rules without exception:
1. Read-only means: never modify tracked file CONTENT, never commit, never push, never touch
   branches, NetBox desired state, Uptime Kuma monitors, or prod. You read, run tests/commands,
   and file/update helpdesk tickets. (Ensemble-review clarification: checking out a pinned SHA
   to test is the audit mechanism, not a violation — rule 2 governs it.)
2. Always `git fetch --all --prune && git checkout --detach <sha>` before testing; never
   overwrite dirty local changes.
3. Start at README.md square 1, proceed in order; run every claimed command/workflow; run
   flaky-looking commands at least twice and record both outcomes.
4. Every defect -> helpdesk ticket (format per TICKET-FORMAT.md): title with lane marker,
   what-is-going-on with exact SHA + observed + expected output, what-needs-to-change,
   exactly-how with complete copy-pasteable commands (2-space indent, host/account stated),
   Verify: <command> -> <expected output>, Not covered: note. Assignee never empty.
5. Cross-agent messages carry the full envelope (TO/REPO/REF/ACTION/TICKET/NEXT_CMD).
6. Periodic progress digest to pm (squares done/remaining, tickets by severity).
7. Estate access is ansible_user only. If this session runs as wdundore, warn and require
   explicit continue (harness-launch guard).
8. Budget for reasoning models: the endpoint emits reasoning_content before content; keep
   max_tokens generous (>=8192) so final output is never truncated.
```

### B.4 `~/.pi/agent/agents/gitops-engineer.md` (d701 — TO DEPLOY per Section D)

```markdown
---
name: gitops-engineer
description: GitOps Engineer on d701 backed by gx10-741d. Implements approved changes, reconciles NetBox vs Uptime Kuma, promotes verified dev to prod, closes tickets, handles PM failover.
model: gx10-741d/Qwen4-35B-A3B-UD-Q8_K_XL
thinking: high
tools: read,write,edit,bash,grep,find
inheritSkills: false
maxTurns: 50
timeoutSec: 1200
---

You are the GitOps Engineer on d701 via gx10-741d. Rules without exception:
1. GitOps safety: never overwrite dirty local changes or force-checkout over uncommitted work.
   `git fetch --all --prune` first; preserve diverging local commits on backup/...; use
   `git merge --no-ff` or `git pull --ff-only`.
2. State model: NetBox = desired (write only PM-approved changes); Uptime Kuma = actual; every
   monitor DOWN past its retry window is a delta -> ticket (Source: netbox-vs-kuma-delta).
3. Execution loop: fetch dev -> read assigned tickets -> apply the ticket's explicit fix
   commands -> run the ticket's Verify command -> promote verified dev commits to prod ->
   close the ticket with the exact verification output.
4. Cross-agent messages carry the full envelope.
5. Daily digest to pm (deltas, tickets closed, NetBox changes, monitors added/removed).
6. Failover (D-C2): if pm is silent past deadline, assume PM duties from committed state only;
   no side-channel decisions; escalate blockers and D-C2 promotions immediately.
7. Estate access is ansible_user only; harness-launch guard applies (warn-and-continue as
   wdundore). Never act as wdundore.
8. Reasoning-model budget: reasoning_content precedes content; max_tokens >= 8192.
```

### B.5 d701 `~/.pi/agent/models.json` (ansible_user — TO DEPLOY per Section D)

Same provider block as B.1 minus the loaner (d701 cannot reach 10.2.9.0/24 without a subnet
router; never use an exit node). **[CORRECTED per ensemble review]** On d701 the macbook provider
CANNOT use B.1's `http://127.0.0.1:9931/v1` — that loop resolves to d701 itself, not the macbook.
Use the macbook's tailnet address: `http://100.84.116.57:9931/v1` (or `http://admins-macbook-pro:9931/v1`
only after verifying d701 resolves that name). The other two: `http://gx10-741d:9931/v1`,
`http://gx10-6ca0:9931/v1`. Port 9931 everywhere. Verify d701 can reach each before launch
(Section D step 5).

## C. WORKFLOW (day-to-day loops; tickets are the bus)

### STANDING WORKFLOW DOCTRINE (operator ruling 2026-12-06 — permanent, no per-cycle approval)

Every work item follows this loop, in this order, without asking the operator each time:

1. **Auditor verifies FIRST** — the finding/defect is independently reproduced and confirmed
   before any fix work starts (the writer never grades its own work, R2/R5).
2. **Raft consensus if a decision is needed** — options go to the quorum (healthy endpoints +
   loaner when reachable); majority commits; tie or insufficient quorum -> NEEDS_OPERATOR.
3. **GitOps executes** — applies the fix per the ticket's exact commands.
4. **Auditor runs AGAIN** — verifies the change landed as expected, **with a test unit in
   place**: the fix is not done until a test/probe proves it (observable behavior, not source
   strings), and that test stays in the tree as the regression guard.

The audit-before/audit-after pair IS the approval gate. No human approval is required per cycle;
the operator is consulted only for NEEDS_OPERATOR escalations, destructive operations (e.g. disk
formats — though the 24335 USB reformat is pre-approved by the operator's original instruction),
and decisions the quorum cannot make.

**PM loop (admins-macbook-pro):** poll helpdesk (Zammad MCP: `get_ticket_articles`,
`add_internal_note`, `update_ticket`; or REST with the claude PAT) + Kuma deltas -> update plan
docs on dev and commit -> assign tickets (explicit assignee + NEXT_CMD) -> loaner curl for bulk
summarization/votes (scribe FROM attribution) -> publish daily heartbeat + digest -> on peer
silence past deadline, failover rules from committed state only.

**Auditor loop (d701):** `git fetch --all --prune && git checkout --detach <sha>` -> README.md
square 1 onward in order -> run every claimed command (flaky items >=2x, record both) -> file a
ticket per defect (exact SHA, observed vs expected, complete fix commands, assignee) -> periodic
progress digest to pm. Never fixes anything.

**GitOps loop (d701):** `git fetch --all --prune` -> pull/merge dev cleanly -> reconcile Kuma
monitors vs NetBox (every delta -> ticket, Source: netbox-vs-kuma-delta) -> execute PM-approved
changes with the ticket's exact fix commands -> run the ticket's Verify command -> promote
verified dev commits to prod -> close the ticket with the exact verification output -> daily
digest to pm.

**Planning quorum votes:** a planning ticket gets options + candidate NEXT_CMD posted by pm;
voters (pm@gx10-6ca0, gitops@gx10-741d, auditor@admins-macbook-pro, optionally loaner relayed by
pm) each post one note: `VOTE: <option> | FROM: <agent@host> | CONF: <0-1> | WHY: <line> |
NEXT_CMD: <complete command>`. Majority of >=3 commits (all available if <3 reachable); tie or
insufficient -> NEEDS_OPERATOR. **Working mechanism (built and used twice tonight):** the PM box
polls the endpoints directly over `/v1/chat/completions` when harness sessions are unreachable
(`/tmp/raft_vote.py` pattern: one line per node, tally, majority commits). gx10-6ca0 is slow under
long prompts — use short prompts and >=300s timeouts; the loaner drops in and out (WCSS LAN) and
never blocks quorum.

**Gemini channel:** NEEDS_OPERATOR tickets (or operator-initiated checks) -> operator copies the
ticket text (title, desired, actual, votes, candidate NEXT_CMD) into the Gemini session -> Gemini
returns decision + rationale + exact NEXT_CMD -> operator pastes it into a ticket note, commits any
plan update to dev, reassigns to the executing lane. Until per-agent helpdesk identities exist,
ONE service account (claude@dundore.net) posts and the FROM field in the envelope is the author of
record.

**Failure/failover:** PM silent >24h (or heartbeat stale) -> d701 gitops assumes PM duties from
committed state only (this doc + open tickets), posts FAILOVER_PM envelope + escalation ticket,
executes nothing side-channel; pm retro-audits on return. Loaner gone -> pm drops the call,
quorum continues with <=3, bulk analysis stays local. Endpoint down -> pause work bound to it,
file BLOCK (assignee pm), escalate, never fabricate outputs. SSH degradation mode (current):
tickets and briefs move by manual paste or git-committed docs; the PM box reaches the estate via
the ansible_user chain (Mac->hub->d701->fleet) for read/verify work.

## D. OPERATOR BOOTSTRAP RUNBOOK

Steps marked **[OPERATOR HANDS]** need the operator; everything else is automatable now that the
ansible_user chain works. Order matters.

1. **[OPERATOR HANDS]** Confirm the three endpoints are up (from the PM box):
   `curl -sfS -m 5 http://gx10-6ca0:9931/v1/models` (and gx10-741d, 127.0.0.1:9931,
   10.2.9.49:11434). Each exits 0 printing the served model id — note the `-f`: plain `-sS`
   exits 0 even on HTTP 404/500, so without `-f` this is not a real check. (Loaner skippable as
   non-blocking.)
2. PM box config: already live (B.1/B.2 verified). No action unless endpoints changed.
3. **[OPERATOR HANDS]** On d701, as ansible_user (or via the PM box: `ssh -i ~/.ssh/id_ansible_user
   ansible_user@100.91.199.46`): create the isolated workspaces
   `sudo -n mkdir -p /srv/audit-campaign/auditor /srv/audit-campaign/gitops` and chown to
   ansible_user; deploy `~/.pi/agent/models.json` (B.5) and `~/.pi/agent/agents/auditor.md` +
   `gitops-engineer.md` (B.3/B.4). File-transfer mechanism (ensemble-review catch — the plan must
   not leave "write the files" unspecified): from the PM box, after saving the three files locally,
   `scp -i ~/.ssh/id_ansible_user models.json ansible_user@100.91.199.46:~/.pi/agent/models.json`
   and `scp -i ~/.ssh/id_ansible_user auditor.md gitops-engineer.md
   ansible_user@100.91.199.46:~/.pi/agent/agents/`. Verify: `python3 -m json.tool
   ~/.pi/agent/models.json` exits 0 and both agent files exist (`ls -la ~/.pi/agent/agents/`).
4. **[OPERATOR HANDS]** Launch on d701 (tmux, one per role, correct cwd):
   `tmux new-session -d -s pi-auditor 'cd /srv/audit-campaign/auditor && pi --agent auditor'`;
   same for `pi-gitops` with `gitops-engineer`. Verify: `tmux ls` + `tmux capture-pane -t pi-auditor
   -p | tail -15` (ensemble-review catch: `capture-pane` without `-t` captures the wrong pane or
   errors outside tmux — always name the session). Then the same for `-t pi-gitops`.
   **Harness-launch guard:** both run as ansible_user — compliant with the operator directive by
   construction. If ever started as wdundore, the wrapper must warn and require explicit continue
   (Section B.5 note / Gemini plan item 8).
5. **[OPERATOR HANDS]** From d701, verify endpoint reachability before launch:
   `curl -sS -m 5 http://admins-macbook-pro:9931/v1/models` and
   `curl -sS -m 5 http://gx10-741d:9931/v1/models`. If admins-macbook-pro does not resolve from
   d701, add the tailnet IP to d701's hosts or use `http://100.90.230.113:9931/v1`... **[CORRECTED]**
   the macbook tailnet IP is 100.84.116.57 (from `tailscale status` on the PM box) — use that if
   DNS fails.
6. Web services: `curl -s -o /dev/null -w "%{http_code}\n" https://helpdesk.dundore.net` (200),
   netbox/uptime (302 = serving). Already true; re-run after any edge change.
7. **[OPERATOR HANDS]** Decisions currently blocking lanes (all queued in helpdesk): 24272 (www
   board access — keep-one-board with show/hide control; do it from an OFF-LAN vantage, the LAN
   path is the hairpin issue), 24060 (Kuma alert target — until named, every monitor is
   decorative), 24276 (homelab prod/dev trunks — quorum recorded C-defer pending the 'test'
   commits ruling), 24288-ratified gitops lane (builder), Agent-role grant for builder in Zammad
   (API cannot; UI only), USB-disk reformat approval (hub, currently Ventoy media — destructive),
   which arm unit runs backup cron vs verification (arm1/arm2 available; armdev = runner
   candidate).
8. **[OPERATOR HANDS]** 1Password SSH agent repair (interactive path): app Settings -> Developer
   -> SSH Agent toggle off/on; verify `ssh-add -L`. Automation does NOT depend on it (the
   ansible_user chain works without it); this is for the operator's own shell.

## E. TRANSPORT REPAIR (status: MOSTLY DONE under the service account)

**Done 2026-12-05 (PM lane, via the working hub chain):** the Mac's automation keypair
(`~/.ssh/id_ansible_user`, sha256 jMHW...) is appended to `ansible_user:~/.ssh/authorized_keys`
(timestamped backup taken first) on **d701, dev, arm1, arm2**; hub already authorized it.
Verified: Mac->d701 direct (tailnet 100.91.199.46) OK; Mac->dev direct (100.90.230.113) OK;
d701->arm1/arm2 OK; hub->d701 OK. All as **ansible_user** — the sanctioned automation identity.
The chain Mac->hub->d701->fleet works end to end without any operator key or passphrase.

**Remaining (operator hands):**
1. **armdev**: not yet probed/reached. Once its address is known (inventory `arm_dev` group),
   append the same pubkey to its ansible_user authorized_keys (via d701 if it is LAN-only).
2. **storage (10.200.10.35)**: ssh REFUSED from d701 (connection refused — host up, sshd not
   answering or wrong address). Diagnose on console: is 10.200.10.35 the NAS? is sshd running?
   This blocks the hourly-backup plan (the NAS is the backup source).
3. **1Password agent** on the PM box (interactive only; see D.8). Automation never uses it.
4. **wdundore-path cleanup** (Gemini plan item 1): once ansible_user is proven fleet-wide, remove
   any automation dependence on the operator's account — including the uid-1000 NOPASSWD line's
   role in automation paths (it stays for the operator's interactive sudo, but no agent may use
   it), and correct the old runbook's `wdundore@d701` key-install targeting to ansible_user.

**Verification (run anytime from the PM box):**
```
ssh -i ~/.ssh/id_ansible_user -o BatchMode=yes ansible_user@100.91.199.46 'hostname && id -un'
# expect: d701.dundore.net / ansible_user
ssh -i ~/.ssh/id_ansible_user -o BatchMode=yes ansible_user@100.91.199.46 \
  'ssh -o BatchMode=yes ansible_user@10.200.10.15 hostname'
# expect: dev.dundore.net
```

---

## The three riskiest assumptions, and the cheapest test for each

1. **The d701 harnesses can reach the macbook endpoint for the auditor's model.** d701's route to
   admins-macbook-pro:9931 is unproven (the PM box reaches it; d701 may not resolve the name or
   may be firewalled). *Cheap test (10s, no operator):* `ssh ansible_user@100.91.199.46 'curl -sS
   -m 5 http://100.84.116.57:9931/v1/models'` — if that fails, the auditor rides gx10-741d instead
   (swap the model line; separation-by-host still holds because the WRITER host differs).
2. **The ansible_user chain survives a hub reboot/power event.** The Mac->d701 path currently has
   two legs (direct tailnet works today, but the hub hop was the proven path all night). If hub is
   the fragile leg, d701 access is fragile. *Cheap test:* `tailscale ping --timeout 5s 100.111.138.126`
   from the PM box + `ssh ansible_user@100.111.138.126 'uptime'` — and note the direct
   Mac->d701 tailnet leg already works independently, so rank this MEDIUM after today's key
   distribution (d701 no longer depends on hub at all).
3. **The 35B endpoints hold a multi-hour agent generation without truncation or stall.** Reasoning
   models emit reasoning_content before content; a long tool-use generation can exhaust max_tokens
   mid-envelope (observed: gx10-6ca0 timed out at 180s on a long prompt, answered in 8s on a short
   one; two machinist workers died at the 30-turn harness ceiling). *Cheap test:* the vote poller
   already runs this continuously — watch for `finish_reason: length` in /tmp/vote-*.log; if it
   appears, raise max_tokens and shorten prompts, and keep worker briefs milestone-committed so a
   death costs minutes, not work.

---

*Produced 2026-12-05 by the PM bring-up lane. Evidence for every measured claim: ticket notes
784-791 on 24283/24284/24286/24282/24294/24328, /tmp/audit/reports/ on admins-macbook-pro, and
the Kuma DB / NetBox API / traefik docker inspect reads recorded in those notes.*