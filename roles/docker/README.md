# docker

Installs a working Docker Engine with the Compose plugin and leaves the service
enabled and started.

- **Fedora / RHEL:** keeps an engine that already works (Fedora's moby-engine
  conflicts with docker-ce); otherwise adds the Docker CE repo and installs
  docker-ce, its CLI, containerd, buildx and compose.
- **Debian / Raspberry Pi OS:** installs the distro `docker.io`, plus
  `docker-compose-plugin` only when the distro ships a candidate (Debian 13
  does not).

No variables. Call it as `dundore.ahab.docker`.

Moved here from dundore-homelab `roles/docker` (its `redhat.yml`, `debian.yml`
and `defaults/` were never included or read, so they were not carried over).
