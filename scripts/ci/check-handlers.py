#!/usr/bin/env python3
"""check-handlers.py — exact-string notify:/handler-name integrity gate.

Ticket 24344 item 1 (HIGH). Runtime handler matching in Ansible is
case-sensitive: a `notify: Restart php-fpm` only fires if a handler is
named exactly `Restart php-fpm`. The 24322 class of defect reached prod
because .ansible-lint's name[casing] downgrade hid the mismatch; that
downgrade is removed, and this script is the regression guard.

Rules:
  * Every `notify:` reference inside roles/<role>/tasks/** must exactly
    match a handler `name:` defined in that same role's handlers/*.yml.
  * Every `notify:` reference in playbooks/*.yml (play-level tasks) must
    exactly match a handler name defined anywhere in the repo (play-level
    handlers resolve against the whole play namespace).
  * Templated references ("{{ ... }}") are skipped — they cannot be
    statically matched; a human owns those.

Exit 0 when every reference resolves; exit 1 and print each broken ref.
"""
import glob
import os
import sys

try:
    import yaml
except ImportError:
    print("PyYAML required", file=sys.stderr)
    sys.exit(2)

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
os.chdir(ROOT)


def handler_names(paths):
    """Collect handler `name:` values from handler files."""
    names = set()
    for p in paths:
        try:
            with open(p) as f:
                data = yaml.safe_load(f)
        except yaml.YAMLError as e:
            print(f"YAML parse error in {p}: {e}", file=sys.stderr)
            sys.exit(2)
        if isinstance(data, list):
            for h in data:
                if isinstance(h, dict) and "name" in h:
                    names.add(str(h["name"]))
    return names


def notify_refs(node, out):
    """Walk a task tree collecting (ref) strings from notify: keys."""
    if isinstance(node, dict):
        for key, val in node.items():
            if key == "notify":
                refs = val if isinstance(val, list) else [val]
                for r in refs:
                    if isinstance(r, str):
                        out.append(r)
            else:
                notify_refs(val, out)
    elif isinstance(node, list):
        for item in node:
            notify_refs(item, out)


def main():
    # Handler names per role, plus repo-wide union.
    role_handlers = {}
    all_handlers = set()
    for hfile in glob.glob("roles/*/handlers/*.yml"):
        role = hfile.split(os.sep)[1]
        names = handler_names([hfile])
        role_handlers.setdefault(role, set()).update(names)
        all_handlers.update(names)
    # Play-level handlers (playbooks/*/handlers/ or handlers at play root)
    for hfile in glob.glob("playbooks/handlers/*.yml"):
        all_handlers.update(handler_names([hfile]))

    broken = []

    # A. Role tasks: refs must match the same role's handlers.
    for tfile in sorted(glob.glob("roles/*/tasks/**/*.yml", recursive=True)):
        role = tfile.split(os.sep)[1]
        with open(tfile) as f:
            try:
                data = yaml.safe_load(f)
            except yaml.YAMLError as e:
                print(f"YAML parse error in {tfile}: {e}", file=sys.stderr)
                sys.exit(2)
        refs = []
        notify_refs(data, refs)
        own = role_handlers.get(role, set())
        for r in refs:
            if "{{" in r:
                continue
            if r not in own:
                broken.append(f"{tfile}: notify '{r}' has no handler in roles/{role}/handlers/")

    # B. Playbook-level tasks: refs must match any repo handler.
    for pfile in sorted(glob.glob("playbooks/*.yml")):
        with open(pfile) as f:
            try:
                plays = yaml.safe_load(f)
            except yaml.YAMLError as e:
                print(f"YAML parse error in {pfile}: {e}", file=sys.stderr)
                sys.exit(2)
        if not isinstance(plays, list):
            continue
        for play in plays:
            if not isinstance(play, dict):
                continue
            # Play-level `handlers:` resolve in the same namespace as the
            # play's tasks, so they join the matching pool for this play.
            pool = set(all_handlers)
            for h in play.get("handlers", []) or []:
                if isinstance(h, dict) and "name" in h:
                    pool.add(str(h["name"]))
            refs = []
            notify_refs(play.get("tasks", []), refs)
            for r in refs:
                if "{{" in r:
                    continue
                if r not in pool:
                    broken.append(f"{pfile}: notify '{r}' matches no handler in the play's namespace")

    if broken:
        print(f"handler check FAILED: {len(broken)} unresolved notify reference(s):")
        for b in broken:
            print(f"  - {b}")
        return 1
    print("handler check: all notify: references exact-match a handler name")
    return 0


if __name__ == "__main__":
    sys.exit(main())
