# docker

Installs a working Docker Engine with the Compose plugin and leaves the service
enabled and started. Call it as `dundore.ahab.docker`. It takes no variables.

- **RedHat family (Fedora, EL):** keeps an engine that already works (Fedora's
  `moby-engine` conflicts with `docker-ce`); otherwise adds the Docker CE repo
  and installs docker-ce, its CLI, containerd, buildx and compose.
- **Debian family (Debian, Raspberry Pi OS):** installs the distro `docker.io`,
  plus `docker-compose-plugin` only when the distro ships a candidate.
- **Any other family:** fails at the first task, naming the host and its family.

The contract (purpose, inputs, what it changes) is the header of
`tasks/main.yml`; this page does not restate it.
