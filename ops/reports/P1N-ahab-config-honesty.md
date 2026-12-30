# P1N-ahab-config-honesty — report

DONE: deleted `config/Makefile.client` (its `apply` is a self-declared
placeholder and its `check` requires a `config.yml` that `config/` never ships).
`config/README.md` now carries the two checks it still performed — `config.yml`
presence and line count — as plain commands under "Checking your configuration",
and line 16 cites the inventory template at its real path `../inventory/production.template`.
Code commit `bfc2caf`; branch `fq-rechk6-ahab-config-honesty` pushed; PR #18 open against `prod`, not merged.

## What changed

- Deleted `config/Makefile.client` (`git rm`). No live references remained —
  repo grep hits were archive docs and an unrelated `inventory/Makefile.client`
  test guard in `tests/unit/test-campaign-fix-guards.sh`.
- `config/README.md` line 16: `- **inventory/production.template** ...` →
  `- **../inventory/production.template** ...` (file exists at repo root, verified).
- `config/README.md`: new short "Checking your configuration" section between
  "Viewing Current Configuration" and "Validation" with the two plain commands:
  `ls config.yml` and `wc -l config.yml`.

## Verification (run in the worktree / sandbox before push)

- Plain commands exercised in a scratch dir: missing file → `ls` and `wc` both
  error (presence check works); present 3-line file → `wc -l` prints `3`
  (line-count check works). Raw: `raw/P1N-ahab-config-honesty-commands.txt`.
- `git ls-tree -r --name-only HEAD config/ | grep Makefile.client` → no match
  (file absent from the branch tree).
- `ls inventory/production.template` → exists, so the corrected `../inventory/...`
  reference from `config/` resolves.
- `gh api user -q .login` → `dundore-llm` before push.

## Rules honored

No merge. No live-machine changes. No secret values. Commits authored as
dundore-llm via `source ~/bin/agent-env`. Progress lines in `/tmp/P1N-ahab-config-honesty-report.md`;
`/tmp/audit/ledger.md` untouched.

## UI-BAR checks run (copy items applied to the new README section)

- Truthful: both commands were executed, not assumed; the cited template path was verified on disk.
- Plain English / sentence case, no exclamation marks, no jargon added.
- Commands are plain shell (`ls`, `wc`) — no env vars or venvs in the block.

PR: https://github.com/waltdundore/ahab/pull/18
