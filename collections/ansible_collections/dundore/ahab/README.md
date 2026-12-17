# dundore.ahab

Shared Ansible collection for the dundore estate (repo: https://github.com/waltdundore/ahab).
Machinery lives once here; each site contributes only inventory, role
assignment + vars, and secret refs (ahab BLUEPRINT.md "Portability Contract").

## Roles

- `dundore.ahab.docker` — fleet-standard Docker Engine install (Docker CE on
  RedHat/Fedora from download.docker.com, distro docker.io on Debian) with a
  configurable `docker_group_members` list (default `[]`).
- `dundore.ahab.selinux` — SELinux policy tooling, booleans (`selinux_booleans: []`),
  and policy modules (`selinux_modules: []`). No-op on hosts without SELinux.

## Install

A site installs this collection in its `requirements.yml`:

```yaml
collections:
  - name: git+https://github.com/waltdundore/ahab.git#/collections/ansible_collections/dundore/ahab
    type: git
    version: v0.1.0
```

then `ansible-galaxy collection install -r requirements.yml`.

Until a tagged release exists, pin to a branch instead:

```yaml
collections:
  - name: git+https://github.com/waltdundore/ahab.git#/collections/ansible_collections/dundore/ahab
    type: git
    version: feat/collection-docker
```
