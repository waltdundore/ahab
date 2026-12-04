# mailcow_config

Configure an **existing** mailcow-dockerized server through its REST API
only, from the Ansible controller (`delegate_to: localhost` — no SSH to the
mail host). It ensures exactly one relayhost, the listed domains (each with a
DKIM key), the listed mailboxes, and the listed aliases exist. Call it as
`dundore.ahab.mailcow_config`.

Idempotent by construction: every object is GET first and created only when
missing (compared by relayhost hostname, domain name, mailbox address, alias
address). A second run reports no changes. After the domains exist, each
domain's DKIM key is generated if missing and then read back, so the role
publishes the fact `mailcow_config_dkim: {<domain>: <dkim_txt>}` for a DNS
repository to publish as the `dkim._domainkey` TXT record.

Every mailcow write answer is an array whose elements must all have
`type: "success"` (mailcow returns HTTP 200 even on failure); anything else
fails the play with mailcow's own `msg`. The API key and every password are
read from files **on the controller** and never appear in logs.

## Variables

| Variable | Default | Meaning |
|---|---|---|
| `mailcow_config_api_url` | — (required) | Base URL of the mailcow server, e.g. `https://mail.example.org`. |
| `mailcow_config_api_key_file` | — (required) | Path on the controller to a file holding the RW API key. |
| `mailcow_config_validate_certs` | `true` | Verify the server's TLS certificate. |
| `mailcow_config_relayhost` | `{}` | Optional: `hostname` (required), `port` (587), `username`, `password_file`. |
| `mailcow_config_domains` | `[]` | List of `domain`, `description`, `relayhost` (bool), `dkim_selector` (`dkim`), `dkim_key_size` (`2048`). |
| `mailcow_config_mailboxes` | `[]` | List of `local_part`, `domain`, `name`, `password_file`, `quota_mb` (MiB). |
| `mailcow_config_aliases` | `[]` | List of `address`, `goto`. |

## Example play

```yaml
- name: Configure mail.example.org through its API
  hosts: mailcow_controllers        # anything reachable; the role talks HTTPS
  gather_facts: false
  vars:
    mailcow_config_api_url: https://mail.example.org
    mailcow_config_api_key_file: /srv/secrets/mailcow-api-key
    mailcow_config_relayhost:
      hostname: smtp.example.org
      port: 587
      username: relay-user@example.org
      password_file: /srv/secrets/mailcow-relay-pass
    mailcow_config_domains:
      - domain: example.org
        description: Primary domain
        relayhost: true
    mailcow_config_mailboxes:
      - local_part: anna
        domain: example.org
        name: Anna Example
        password_file: /srv/secrets/mailbox-anna-pass
        quota_mb: 3072
    mailcow_config_aliases:
      - address: sales@example.org
        goto: anna@example.org
  roles:
    - role: dundore.ahab.mailcow_config

# The DKIM TXT records for a DNS repo are now in:
#   hostvars[...].mailcow_config_dkim   # {example.org: "v=DKIM1;..."}
```

## What it never does

- **Never deletes** a relayhost, domain, DKIM key, mailbox or alias.
- **Never changes** an existing object: no mailbox password is ever reset, no
  quota or setting of an existing domain or mailbox is edited.
- **Never touches the mail host directly** — no SSH, no files, no commands on
  the server; only its REST API is called.
- **Never logs** the API key, the relay password, or mailbox passwords.
- **Never runs a write in check mode** — check mode still performs the GETs
  and reports what would be created.
- **Never invents site data** — hostnames, domains, addresses and paths come
  only from the caller's inventory; the defaults hold neutral ports only.
