# service_account

The one account automation uses on a node: its own group, its SSH keys, a sudo
rule that visudo checks before it is installed, and SELinux labels sshd will
read. Call it as `dundore.ahab.service_account`.

The site passes the account name and its public keys. The defaults are the
strict choices (locked password, `authorized_keys` written whole); a site that
still depends on the account's password, or on keys added by hand, passes
`service_account_password_lock: false` or `service_account_exclusive_keys:
false` until it no longer does.

An account that must never become root (an agent's own account) passes
`service_account_sudo_rule: ""`: no rule is installed, and a drop-in the
account had before is removed.

The contract is the header of `tasks/main.yml`; the knobs are in
`defaults/main.yml`.
