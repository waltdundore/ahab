# Ahab Inventory

![Ahab Logo](../docs/images/ahab-logo.png)

This repository contains your computer and server inventory - the list of machines Ahab will manage.

**📖 For complete documentation, see the [main README](../README.md)**

## What's in This Repo

- **dev/** - Development/testing inventory
- **prod/** - Production inventory (real computers)
- **workstation/** - Personal workstation inventory
- **vagrant.py** - Dynamic inventory for Vagrant VMs

## Templates — which one a new site copies

- **`fleet.template`** — copy this for a new **site**: a group of machines whose
  records live in NetBox. It is a dynamic-inventory plugin config, so the site's
  hosts are pulled from NetBox at run time instead of hand-typed addresses.
- **`production.template`** — copy this for a **single machine** Ahab deploys to
  (a local workstation, or one remote box over SSH). It is a static inventory
  skeleton with `{{ADMIN_USER}}` / `{{CONNECTION_TYPE}}` placeholders.

Either way, keep the copy out of git: this directory tracks only `*.template`
and `*.example` files, and a real per-site file is not covered by the current
ignore rules.

## Structure

```
inventory/
├── dev/
│   └── hosts.yml          # Test computers
├── prod/
│   └── hosts.yml          # Production computers
└── workstation/
    └── hosts.yml          # Your personal machines
```

## Quick Start

1. Copy the example file:
   ```bash
   cp dev/hosts.yml.example dev/hosts.yml
   ```

2. Edit `dev/hosts.yml` with your computers:
   ```yaml
   all:
     children:
       lab_computers:
         hosts:
           lab-pc-01:
             ansible_host: 192.168.1.101
           lab-pc-02:
             ansible_host: 192.168.1.102
   ```

3. Test connection:
   ```bash
   ansible all -i dev/hosts.yml -m ping
   ```

## Links

- **[Main Documentation](../README.md)** - Start here
- **[Documentation map](../docs/DOCUMENTATION_MAP.md)** - How to organize your computers
- **[Testing Guide](../TESTING.md)** - Dev → Prod promotion
