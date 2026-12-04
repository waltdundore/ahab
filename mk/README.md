# mk/ — the shared make vocabulary

Every repo in the estate speaks **one** make language. `mk/common.mk` (owned by
ahab) defines the verbs and the menus; each repo vendors a copy and adds only
its own targets.

## The vocabulary

| Verb | Plain English | Requires |
|---|---|---|
| `help` | the short menu (targets tagged `##H`, max 15 lines) | — |
| `help-all` | every documented target, grouped by file | — |
| `doctor` | is my environment healthy? | `doctor-impl` |
| `gate` | quality gate before deploy | `gate-impl` |
| `lab-up` | bring the lab up | `lab-up-impl` |
| `lab-check` | verify the lab is healthy | `lab-check-impl` |
| `lab-down` | tear the lab down | `lab-down-impl` |
| `status` | what is running | `status-impl` |
| `deploy SERVICE=name` | deploy one service | `SERVICE=`, `deploy-impl` |
| `check SERVICE=name` | check one service | `SERVICE=`, `check-impl` |

Calling a verb the repo has not claimed fails with
`make <verb>: this repo does not implement <verb>.` — no silent success.

## Vendor it

```sh
cp <ahab>/mk/common.mk <your-repo>/mk/common.mk
```

Then, in your repo's `Makefile` (before any target of the same name you keep):

```make
COMMON_MK_NATIVE_VERBS := status   # optional: verbs you already own natively
include mk/common.mk
```

Do not edit the vendored copy. Repo-specific targets go in your own Makefile.

## The hook contract

To implement a verb:

1. List it in `COMMON_MK_VERBS` (a plain word list, e.g.
   `COMMON_MK_VERBS := gate lab-up status`).
2. Provide a `<verb>-impl` target that does the work and **ends with
   `$(call done)`**, after setting the three variables `done` prints:

```make
COMMON_MK_VERBS := status

status-impl: COMMON_MK_DONE_WHAT    = checked what is running
status-impl: COMMON_MK_DONE_SUCCESS = you see a status line per component
status-impl: COMMON_MK_DONE_NEXT    = make lab-up if something is stopped
status-impl:
	@echo "status: all good"
	$(call done)
```

`done` prints exactly:

```
Done: <COMMON_MK_DONE_WHAT>
Success looks like: <COMMON_MK_DONE_SUCCESS>
Next: <COMMON_MK_DONE_NEXT>
```

Every verb ends by saying what happened, what success looks like, and what to
do next — that is the contract, not a suggestion.

If your repo already has a target with a verb's name (ahab has a native
`status`), list the verb in `COMMON_MK_NATIVE_VERBS` **before** the include;
common.mk then skips defining that dispatcher and your target wins.

## Menus and comment tags

- `target: ##H description` → appears in `make help` (plain English, aligned,
  hard-capped so the menu stays at most 15 lines plus the footer).
- `target: ## description` → appears in `make help-all` only.
- A description must never contain the literal string `## `.

## Drift check

The vendored copy must stay byte-identical to ahab's. From any checkout:

```sh
bash <ahab>/mk/drift-check.sh <your-repo>/mk/common.mk <ahab-checkout> [ref]
```

Exit 0 = no drift; exit 1 = drift, with a unified diff summary on stderr;
exit 2 = usage error. If `<ref>` (default `HEAD`) has no committed
`mk/common.mk` — a fresh, uncommitted slice — the script compares against the
ahab working-tree copy and says so. Wire it into CI as a gate step.

## Compatibility

GNU make 3.81 (macOS default) and 4.x. Recipes run under `/bin/bash`
(`SHELL := /bin/bash` is set by common.mk), so bashisms are allowed in
recipes — but keep the make-level syntax 3.81-compatible (no `$(file ...)`
beyond 3.81's support, no `define`-in-`define`, etc.).