# compose_app

Runs one module's compose stack from the module's own repo, at a pinned ref,
with the calling site's network and proxy layer applied on top. Call it as
`dundore.ahab.compose_app`.

A module is a repo that ships a `compose.yaml` holding app services only (no
reverse proxy). The site passes its source, either a directory on the
controller (a git submodule it pins: the host needs no git credential) or a
repo plus ref the host can clone, and a
`compose_app_site_override` mapping, which the role writes as
`compose.site.yaml` and applies last. That is where the site's Traefik labels
and edge network go, so the module never names a hostname.

The contract (inputs, what it changes) is the header of `tasks/main.yml`;
defaults are in `defaults/main.yml`.
