# chrony

Runs chronyd against the NTP sources the site declares. Call it as
`dundore.ahab.chrony`.

- **Required:** `chrony_servers`, a non-empty list of NTP sources from the
  site's inventory. The role carries none of its own and stops with a message
  naming the variable when it is unset or empty.
- **Optional:** `chrony_package` (default `chrony`).
- **RedHat and Debian families:** the config path, drift file and drop-in
  directory differ per family (Debian reads `/etc/chrony/chrony.conf`); the
  role picks them from `ansible_facts['os_family']`.

The config is written before the service starts, so a first converge never
runs chronyd against the distro default. The contract (purpose, inputs, what
it changes) is the header of `tasks/main.yml`; this page does not restate it.
