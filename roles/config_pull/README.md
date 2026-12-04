# config_pull

Pull-mode convergence agent: a systemd service and timer that run `ansible-pull` from a site-supplied git repository.

## Usage

Call as `dundore.ahab.config_pull`. The site must define:
- `config_pull_repo`: Git URL (HTTPS or SSH).
- `config_pull_playbook`: Path to the playbook within the repo.
- `config_pull_user`: User account to run as.
- `config_pull_ref`: the branch to pin (no default: never the remote's HEAD).

**Note:** This role does **not** create users. The `config_pull_user` account must be provisioned by another role (e.g., `dundore.ahab.service_account`) before running this role.

## Knobs

- `config_pull_dir`: Checkout directory (default: `<the account's home>/.ansible/pull/<hostname>`; home and group come from getent).
- `config_pull_on_boot`: Delay after boot before first run (default: `10min`).
- `config_pull_on_unit_active`: Interval between runs (default: `15min`).
- `config_pull_randomized_delay`: Randomized delay to spread load (default: `15min`).
- `config_pull_inventory`: Optional path to inventory file.
- `config_pull_private_key`: Optional path to SSH private key for git access.
- `config_pull_known_hosts`: Optional list of pinned SSH host keys (`[{name, key}]`).

## Notes

- Requires `git` and `ansible-core`.
- Asserts that the repo URL does not contain embedded credentials in HTTPS URLs.
- Uses `--only-if-changed` to avoid unnecessary runs.
- SSH host keys are pinned via `config_pull_known_hosts`; no `ssh-keyscan` is performed.
