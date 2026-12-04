# llama_server

Runs one llama.cpp model as a systemd service — `llama serve ...` under
`Type=simple`, `Restart=always`, `WantedBy=multi-user.target` — so the
server survives reboots and is never a tmux session (helpdesk #24073).
Call it as `dundore.ahab.llama_server`.

The role asserts the site named the binary, the account and the model before
anything on the host changes, renders `/etc/systemd/system/<unit>.service`
from `templates/llama-server.service.j2`, and then waits on
`http://<host>:<port>/v1/models` until the exact model id is served. The
first start can take a long time: it downloads the model.

## Variables

| Variable | Default | Meaning |
|---|---|---|
| `llama_server_bin` | *(required)* | Path to the llama.cpp server binary. |
| `llama_server_user` | *(required)* | Existing account to run as. The role never creates users. |
| `llama_server_model` | *(required)* | Model reference for `-hf`; the readiness wait matches it against `/v1/models`. |
| `llama_server_host` | `127.0.0.1` | Bind address. Site sets its tailnet IP for tailnet-only. |
| `llama_server_port` | `9931` | TCP port. |
| `llama_server_ctx` | `0` | `--ctx-size`; 0 omits the flag. |
| `llama_server_parallel` | `0` | `--parallel` slots; 0 omits the flag and lets the binary auto-size. |
| `llama_server_spec_type` | `""` | `--spec-type` value (comma list: `none`, `draft-simple`, `draft-eagle3`, `draft-mtp`, `ngram-simple`, ...). `draft-mtp` uses the model's own MTP head — no draft model needed. |
| `llama_server_spec_draft_n_max` | `0` | `--spec-draft-n-max N`; 0 uses the binary default (3). Requires `llama_server_spec_type`. |
| `llama_server_spec_draft_hf` | `""` | `--spec-draft-hf <user>/<model>[:quant]` — a Hugging Face draft repo. Requires `llama_server_spec_type`. |
| `llama_server_spec_draft_model` | `""` | `-md <file>` — a LOCAL draft model file. Requires `llama_server_spec_type`. |
| `llama_server_reasoning_preserve` | `null` | The binary default is ENABLED: `null` omits the flag; `true` passes `--reasoning-preserve`; `false` passes `--no-reasoning-preserve`. |
| `llama_server_chat_template_kwargs` | `{}` | Non-empty dict passes `--chat-template-kwargs '<dict \| to_json>'` as ONE argv element. |
| `llama_server_kv_unified_per_slot` | `0` | `--kv-unified-per-slot N`; 0 omits the flag. |
| `llama_server_extra_args` | `[]` | Extra argv tokens, each quoted as one argument. |
| `llama_server_env_file` | `""` | Optional `EnvironmentFile` path (e.g. for `HF_TOKEN`). Only the path, never a value, lands in the unit. |
| `llama_server_unit_name` | `llama-server` | Unit name; file is `<name>.service`. |
| `llama_server_ready_timeout` | `1800` | Readiness wait budget; retries are timeout / 10 at a 10s delay. |

## Example — a GPU host on the tailnet

```yaml
- name: Serve the coding model on the GPU box
  hosts: gpu_host
  become: true
  roles:
    - role: dundore.ahab.llama_server
      vars:
        llama_server_bin: /usr/local/bin/llama-server
        llama_server_user: llama
        llama_server_model: ggml-org/Qwen3-Coder-30B-GGUF
        llama_server_host: 100.x.y.z        # this host's tailnet IP
        llama_server_port: 9931
        llama_server_ctx: 32768
        llama_server_parallel: 4
        llama_server_spec_type: draft-mtp    # the model's own MTP head
        llama_server_reasoning_preserve: null   # binary default (enabled)
        llama_server_chat_template_kwargs:
          preserve_thinking: true
        llama_server_env_file: /etc/llama-server/hf_token.env
        llama_server_extra_args:
          - --jinja
          - --flash-attn
```

The contract is the header of `tasks/main.yml`; the knobs are in
`defaults/main.yml`.

## What it never does

- **No user creation.** `llama_server_user` must already exist; the task
  fails with a pointer when the passwd entry is missing.
- **No model file management.** Downloads happen inside the binary's own
  cache on first start; the role only waits for the server to answer.
- **No firewall.** Opening (or not opening) the port is the site's job.
- **No secrets in the unit.** Credentials travel in `llama_server_env_file`;
  the unit carries the path only.
