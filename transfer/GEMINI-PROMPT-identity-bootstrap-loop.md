# Prompt for Gemini — plan: estate automation identity, bootstrap, CI/CD, and closing the loop

Copy everything below the line into the Gemini session. It is self-contained.

---

You are planning a fix for a home-lab estate ("dundore") whose automation was built to depend on the operator's personal login. Produce a numbered, executable plan. Reason only from the evidence below; where you need a fact you do not have, list it as a check to run, not an assumption.

## The operator's directives (verbatim intent)

1. Automation logins switch from the operator's personal account (`wdundore`) to the service account (`ansible_user`) on every machine — "creating a computer account on all the machines that don't have it."
2. Verify Ansible is properly pushing and creating correct state.
3. Verify all bootstrap items are best practice, use sound access practice, and require no user intervention.
4. Jenkins (locally) orchestrates complex CI/CD and automation workflows.
5. "Closing the loop": Uptime Kuma plus verification that services are indeed still running as intended — not just status codes, but content and job success.
6. New workloads already queued: an hourly NAS->USB backup (USB disk now attached to `hub`), a second arm unit verifying each backup ran, and `armdev` as a GitHub runner.
7. **Harness-launch guard (operator directive, 2026-12-05):** whenever the `pi` or `claude` agent harness is started on d701, dev, or admins-macbook-pro, it must EITHER run as `ansible_user` (su/switch to the automation account before doing any work) OR print a clear warning that it is running as `wdundore` and give the operator an explicit option to continue or abort. No silent operation as the operator's personal account.

## Measured current state (2026-12-05, from the PM box and via hub)

### Access matrix (ssh, all attempts BatchMode)
- Mac (admins-macbook-pro) -> `hub` (100.111.138.126) as `ansible_user`: WORKS (key `~/.ssh/id_ansible_user`).
- `hub` -> `d701` (10.200.10.10) as `ansible_user`: WORKS (hub holds a LAN key).
- `d701` -> `dev` (10.200.10.15), `arm1` (10.200.10.101), `arm2` (10.200.10.102) as `ansible_user`: WORK.
- Mac -> `d701` as `ansible_user`: REFUSED (all four local key pairs) — d701 has the account but not the Mac's key.
- Mac -> `dev` as `ansible_user`: REFUSED. `armdev`: not yet probed.
- `storage` (10.200.10.35, the NAS candidate) :22 from d701: CONNECTION REFUSED — host up, sshd not answering (or wrong address).
- The Mac's 1Password ssh agent fails at signing (operator's interactive path is also broken); automation cannot fall back to it.

### Identity/bootstrap facts
- `dundore-homelab/inventory/group_vars/all.yml`: `ansible_user: "{{ fleet_login_user | default(mgmt_username | default('ansible_user')) }}"` with the comment "CONNECTION user != TARGET account ... fleet_login_user is the seam: pass the identity that already works (bootstrap phase)". The bootstrap phase has been passing the operator's working identity — this is the dependency to remove.
- d701: uid 1000 (the operator) has NOPASSWD ALL; the estate rule "never act as wdundore" is written down but not enforced (helpdesk FS#48 / ticket 24295 lineage).
- An earlier campaign runbook (yours, 2026-12-04) directed installing automation public keys into `wdundore@d701:~/.ssh/authorized_keys` — wrong target account; that repair was never executed.
- Existing building blocks to reuse, not reinvent: ahab roles `dundore.ahab.service_account` (v0.4.0), `dundore.ahab.baseline`, `dundore.ahab.config_pull`; dundore-homelab `roles/base` (management account), `playbooks/push-converge.yml`.
- Naming law: d701 = prod controller, dundore-sager = dev, hub = automation/backup hub, arm1/arm2 = arm fleet, armdev = arm dev, storage = NAS.

### Services state (measured)
- Front door: Traefik on d701 is HEALTHY — internal path (`--resolve www.dundore.net:443:10.200.10.10`) returns 200 with full content (517645 bytes, "Dundore board • Homarr") from BOTH hub and dev vantages; `/services/` 200 (36814 bytes, "Dundore — Services & status"); `/directory/` 302 to Authentik SSO. The public-IP path (162.192.61.105) times out FROM INSIDE the LAN (the ATT router does not loop back); external clients get 200. So "www is down" is a vantage fact, not a service fact.
- www content decision pending (ticket 24272): the public Homarr board and the /services/ catalogue both list personal financial service names (banking, credit bureaus, bills) without sign-in. Operator decision on record: keep ONE board, operator chooses what shows/hides — blocked until the operator can reach www (the hairpin issue) or the board access is set from an off-LAN vantage. The flagship flip (Homarr priority 300->60, branch `integration/geekend-front-door`) is NOT deployed.
- Jenkins on dev :18080: DOWN — nothing listening (monitor 24284 is correct).
- `uptime-kuma-mcp` monitor targets hub:3032: nothing listens on 3032 on hub (only 80/443) — the service was never deployed there or moved (monitor 24286).
- Uptime Kuma: 30 monitors, 25 UP, 5 DOWN; ZERO notification channels (decision 24060 pending) — a DOWN alert reaches nobody today.
- CI: GitHub Actions runs on GitHub-hosted ubuntu-latest (`.github/workflows/test.yml`), currently green; no self-hosted runners; `armdev` is the candidate.
- USB disk on hub: 1.8 TB Western Digital, currently carrying Ventoy boot media (exfat + VTOYEFI partitions) — it must be reformatted for backup use (destructive; operator approval required first).

## What the plan must deliver

1. **Identity matrix + account rollout.** Per host (d701, dev/sager, hub, arm1, arm2, armdev, storage, walt-hp, ruckus, switch, icx8200, att-router): does `ansible_user` (or the designated automation/computer account) exist, which key pairs authorize it, what sudo posture does it need. Rollout order that never loses access: add the automation key first, verify login, then remove dependence on the operator's identity. State exactly how `never act as wdundore` becomes mechanically enforced (not just written down), and what happens to uid 1000's NOPASSWD line.
2. **Bootstrap seam fix.** The `fleet_login_user` seam must resolve to the automation account fleet-wide; show the inventory/role changes and the migration order so no converge breaks mid-flight.
3. **Bootstrap audit.** A checklist applied to every bootstrap item (bootstrap_repo.yml, bootstrap.sh, ahab baseline/config_pull, roles/base, install-prerequisites): is it best practice, does it use sound access practice, does it require the operator to intervene? Flag each item that does not, with the fix.
4. **Ansible state verification.** How to prove pushes create correct state: fleet-wide `--check --diff` converge runs, a drift report (desired vs actual per host), and a gate that fails on drift. Include the d701 push-converge path and the config_pull path.
5. **Jenkins restoration + orchestration.** Bring Jenkins back on dev (:18080 is dead — diagnose: container? service? port?), then the workflows it should orchestrate locally: lab gate runs, backup verification, ARM builds/tests, doc-truth sweeps, ticket intake. Say what runs on Jenkins vs GitHub Actions vs Kuma.
6. **armdev GitHub runner.** Registration path (operator creates the runner token in repo settings), install under the automation identity, labels, what jobs move to it.
7. **USB backup loop.** Format approval step (destructive — operator hands), filesystem choice for hourly NAS->USB copies (the NAS source is the `storage` host whose :22 is currently refused — diagnose that first), the hourly cron on one arm unit, the verification job on the other arm unit (checksum + job-log check, not just "cron exited 0"), a Kuma monitor for backup success, and NetBox rows for the disk and the jobs.
8. **Harness-launch guard.** The concrete mechanism on all three hosts (d701, dev, admins-macbook-pro): a wrapper for `pi`/`claude` (PATH-shadowing bin, shell function, or systemd User= switch) that checks the invoking identity at start — if not `ansible_user`: on the estate hosts, switch to `ansible_user` (or refuse with instructions); on the Mac (where the automation account may not exist yet), print the warning and require an explicit continue/abort choice. State how the guard stays effective (what bypasses exist, and why the real enforcement is key/account distribution rather than the wrapper itself), and whether `ansible_user` must be created on admins-macbook-pro as part of item 1.
9. **Closing the loop.** Kuma probes that verify "running as intended" rather than status codes: content-level checks (title/marker strings in the body, size sanity — the 200-with-empty-body case), backup-job success monitors, NetBox(desired) vs Kuma(actual) reconciliation as a scheduled job whose deltas auto-file tickets, and the alert-target decision (24060) that makes any of this loud when it breaks. Include the front-door content decisions (24272 board access; flagship flip deploy) as the first content-correctness items.

## Constraints

- The operator's console is the only out-of-band path; every step must say whether it is git/ansible, d701 console, router UI, or operator-only.
- Formatting the USB disk is destructive — approval gate before it.
- Do not depend on the operator's passphrase anywhere; the plan must work when the operator is asleep.
- Reuse the existing ahab/homelab roles; no new frameworks.
- Tailnet and lab-LAN paths both exist; say which each command uses.

## Output format

Numbered phases, each with: exact commands (complete, no shorthand), the host/account they run as, a verify command with expected output, rollback, and what only the operator can do. End with: the three cheapest tests that de-risk the whole plan, and the ordering rationale (what unblocks what).