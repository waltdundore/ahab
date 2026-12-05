You are advising on the configuration and bootstrap of a multi-agent software operation. Give me concrete, executable guidance — not generalities. The full campaign plan document is attached; everything below is the context you need even if you cannot read the attachment.

## Mission

Run an audit campaign against a homelab estate of Linux hosts and repos. Three functional roles:
- PM: plans, directs, approves; owns plan documents and assignments.
- Auditor: tests every part of the projects repeatedly (starting at README.md "square 1"), files tickets for every defect with full non-abbreviated fix commands, never fixes anything.
- GitOps Engineer: implements approved changes, keeps NetBox (desired state) and Uptime Kuma (actual state) honest, promotes dev→prod, closes tickets with verification proof.

Every delta between desired and actual state becomes a helpdesk ticket. Tickets are the universal message bus and the durable decision log. A front-end model (Gemini, i.e. you) is available to the operator as an external decision channel: tickets get copied to Gemini, answered, and reassigned back to the executing agent.

The usual high-end model channel (Claude) is down until Sunday 18:00. Everything must run on the local fleet below.

## The fleet (all measured, same 35B-class model on every endpoint: Qwen4-35B-A3B GGUF UD-Q8_K_XL)

| Endpoint | Hardware/network | Measured speed | Notes |
|---|---|---|---|
| gx10-6ca0 | dedicated Linux GPU host, tailscale | ~40 tok/s | PM's model host |
| gx10-741d | dedicated Linux GPU host, tailscale | ~40 tok/s sustained under 169k-token context | deepest observed context |
| admins-macbook-pro | macOS laptop, tailscale + local wcss LAN | ~15 tok/s | slowest; hosts an inference server agents ride |
| loaner 10.2.9.49 | friend's machine, wcss LAN only, NOT on tailscale | ~53 tok/s | query-only HTTP (Ollama), no write access, reachable only from admins-macbook-pro and the gx10 units, no availability promise |

Other machines: d701 (Linux, tailscale + lab LAN 10.200.10.10) hosts the worker harnesses; arm2 hosts the helpdesk service; netbox.dundore.net and uptime.dundore.net and helpdesk.dundore.net are live web services.

## The harness software ("pi")

Each machine can run a pi agent session. Configuration surface (exact, verified):
- ~/.pi/agent/models.json: { "providers": { "<name>": { "name", "baseUrl" (OpenAI-compatible endpoint), "api": "openai-completions", "apiKey", "models": [ { "id", "name", "reasoning": true, "contextWindow": 1048576, "input": [...], "cost": {...} } ] } } }
- ~/.pi/agent/agents/<name>.md: markdown with YAML frontmatter — name, description, model: <provider>/<model-id>, thinking: low|medium|high, tools: <allowlist>, inheritSkills, maxTurns, timeoutSec — then the agent's system prompt body.
- Sessions can be named with /alias so peer sessions can address them; an intercom extension provides session-to-session messaging on one machine and (via ssh) to name@machine on another.
- Inference endpoints expose OpenAI-compatible /v1/chat/completions; the model thinks in a separate reasoning_content field before content (budget max_tokens accordingly).

## Established doctrine (already operator-approved; critique only if you have a strong reason)

1. Git is the log: any decision not committed (plan doc) or ticketed (helpdesk) is non-actionable.
2. Role = host: the writer must never audit its own work; separation is proven by host, not model name.
3. One ledger per fact class: decisions→tickets, code/state→git, desired→NetBox, actual→Uptime Kuma.
4. Loaner is a stateless analyst: bulk digestion, drafts, and votes only; no write access; the campaign must survive its disappearance.
5. Message envelope for every cross-agent message about code or state: TO / REPO / REF (branch@sha) / ACTION / TICKET / NEXT_CMD (full command, never abbreviated).
6. Ticket lanes by assignee type: auditor (test→evidence→close or reassign), gitops-engineer (implement→verify→close with proof), planning (quorum vote: agents reply in parallel with VOTE envelopes — VOTE/FROM/CONF/WHY/NEXT_CMD — majority of ≥3 commits, tie or no-quorum → NEEDS_OPERATOR, decided by the operator via Gemini).
7. Failover: if the PM is silent past deadline, the gitops harness assumes PM duties from committed state only; no side-channel decisions.
8. Operator updates: the queue is the status board; daily digest ticket; immediate escalation only for operator-only actions, failover events, and BLOCKs; daily heartbeat.

## Current blockers (measured)

- ssh from admins-macbook-pro to d701 and arm2 is refused with all available keys; the 1Password ssh agent lists its key but signing fails ("communication with agent failed"). This blocks the helpdesk CLI, cross-machine intercom, and remote tmux reads.
- No per-agent helpdesk identities yet; one service account posts for all agents, attribution lives in the message envelope.
- No NetBox/Uptime Kuma API tokens on the PM machine.

## What I need from you

A. TOPOLOGY: Given the measured speeds and the doctrine, how many pi harnesses should run, and which role on which machine? Consider: operator oversight (the operator watches screens and interjects), coordination overhead, writer/auditor separation, the 15 tok/s host being the natural auditor host, and the loaner's unreliability. Justify each assignment.

B. PI CONFIGURATION: Exact files to create or change on each machine — models.json provider entries, and the agents/*.md bindings (which agent names ride which provider, thinking level, maxTurns, timeoutSec) for the PM, auditor, and gitops roles. Provide complete file contents, not sketches.

C. WORKFLOW: The concrete day-to-day loop per role using tickets as the bus, including how planning-quorum votes are cast and counted, how the Gemini channel fits (ticket → operator copies to Gemini → answer reassigned back), and the failure/failover path.

D. OPERATOR BOOTSTRAP RUNBOOK: Numbered steps, in order, telling the operator exactly what to do on each machine to bring the campaign up: which machine starts first, which commands to run (server startup, pi session launch, /alias naming, ssh key setup, verification after each step), and how to verify each step succeeded. Mark every step that requires the operator's hands.

E. TRANSPORT REPAIR: The exact steps to restore ssh identity from admins-macbook-pro to d701/arm2 (key generation, where public keys go, 1Password agent repair path), so helpdesk CLI and cross-machine messaging work.

Output format: sections A–E in order; every command complete and copy-pasteable (explicit paths, hosts, flags — no "..." or shorthand); every config as a complete file; every runbook step with its verification command; end with the 3 riskiest assumptions in your own plan and how to test each cheaply.