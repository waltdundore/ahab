# mcp_http (DEV-ROLE DR1)

Serves the estate's repo-local MCP servers (`mcp/*/server.py`, stdio-only today
on Walt Mac) over the MCP HTTP+SSE transport so tailnet clients — pi, Claude,
feeders — reach the same tools from anywhere (DEV-ROLE split (a): dev is the
LAN-side tool host; it holds the docker sockets / journald / hub reach the
tailnet-only boxes lack).

- **Default off.** `mcp_http_enabled: false` everywhere; a non-opted host runs
  one skipped debug task.
- **Tailscale-bind gate.** Bind must be a Tailscale CGNAT IPv4 (100.64.0.0/10);
  empty, `0.0.0.0`, and LAN addresses are rejected — twice: in
  `tasks/main.yml` (assert) and again inside `bridge.py` (`check_bind`) at
  start (defense in depth). Estate pattern: `roles/llama_alert_intake`.
- **Endpoint by deploy_env.** GitOps ruling: the branch selects the env; the
  role derives it from inventory group membership (`production`→prod,
  dev/development→dev; explicit `mcp_http_deploy_env` wins) and resolves the
  client endpoint from `inventory/fleet.yml` `mcp.http.endpoint_hosts`
  (D-47: addresses live only in inventory, never in role code; an env whose
  value is `""` is UNMEASURED and enabling it fails loud — never invent
  addresses). `inventory/fleet.yml` is operator-local (real inventory is
  gitignored by policy), so it is optional: pass `mcp_http_bind` /
  `mcp_http_endpoint_hosts` with `-e` instead if you have no fleet.yml.
- **Zero pip dependencies.** `bridge.py` is stdlib-only, speaking the MCP
  HTTP+SSE wire format (GET `/<name>/sse` opens the stream, first `endpoint`
  event carries the POST URL; JSON-RPC replies arrive as `message` events) —
  what httpx-sse-based MCP clients expect. `GET /health` answers bind/env/servers.

Usage: see the header of `playbooks/deploy_mcp_http.yml`.
