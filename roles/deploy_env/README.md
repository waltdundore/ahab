# deploy_env — the branch name IS the environment

Single environment selector for the estate (Walt ruling 2026-12-30:
"branch name = environment variable"). The checked-out git ref is the only
fact; nothing else passes an environment flag.

## Contract

| Checkout branch | `deploy_env` | `site.gate` |
|---|---|---|
| `prod` | `prod` | `approval` |
| `production` (legacy alias, until BR-PLAN renames) | `prod` | `approval` |
| `dev` | `dev` | `none` |
| anything else (`feature/x`, detached HEAD) | **fails closed** — feature branches are Vagrant/local only |

## Usage

Sites inherit the resolver by importing it in `site.yml` pre_tasks:

```yaml
pre_tasks:
  - import_role:
      name: deploy_env
      tasks_from: derive
```

Then read the dict (vars/main.yml):

```yaml
svc_fqdn: "{{ service_name }}{{ site.suffix }}.dundore.net"
```

- AWX: the project's `scm_branch` checkout IS the env — pass nothing.
- CI: `GITHUB_REF_NAME` is the same branch — same resolver, no per-branch copy.
- Local make runs: the working checkout feeds the same fact.

Override (documented escape hatch, e.g. test harness):
`-e deploy_env_git_dir=/path/to/checkout` or `-e deploy_env=prod`.

## Test

```bash
ansible-playbook roles/deploy_env/tests/deploy_env_test.yml
```

Builds throwaway git repos for `prod`, `production`, `dev`, `feature/x` and
asserts the table above (feature/x must fail with the feature-branch
message). No live machines, no network, no secrets.