# baseline

OS baseline for RedHat and Debian hosts: automatic security updates, locale/timezone, auditd, fail2ban, firewalld, and sshd hardening.

Call it as `dundore.ahab.baseline`.

## Requires collections

- `community.general`
- `ansible.posix`

## Required Site Variables

The following variables MUST be defined in `inventory/group_vars/all.yml`:

- `baseline_timezone`: System timezone (e.g., "UTC").
- `baseline_locale`: System locale (e.g., "en_US.UTF-8").
- `baseline_firewall_zone`: Firewalld zone name (e.g., "public").
- `baseline_firewall_services`: services to allow (e.g., `["http", "https"]`): firewalld service names on RedHat, `/etc/services` names on Debian (ufw). ssh is always allowed.
- `baseline_sshd_allow_users`: users sshd lets in (AllowUsers). **Must include the account the run logs in as**: the role reads it on the host (`id -un`) and refuses to continue otherwise.

## Optional Knobs

Feature toggles and tuning parameters are in `defaults/main.yml`:

- `baseline_<feature>_enabled`: Toggle features (locale, updates, auditd, fail2ban, firewall, sshd_hardening).
- `baseline_dnf_automatic_*`: Tune dnf-automatic behavior.
- `baseline_fail2ban_*`: Tune fail2ban behavior.

## Notes

- Tailscale, user management, and `/etc/hosts` are **not** managed by this role. Sites should handle these separately.
- sshd settings go in the drop-in `/etc/ssh/sshd_config.d/00-ahab-baseline.conf` (the first value sshd reads wins), installed only after `sshd -t` accepts it.
- `baseline_dnf_automatic_timer` names the timer to enable; on Fedora 43 `dnf-automatic.timer` works (measured).
