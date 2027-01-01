# Release Checklist

![Ahab Logo](images/ahab-logo.png)

## Pre-Push Validation (MANDATORY)

Run this before every push to a trunk branch (`dev`/`prod`):

```bash
./scripts/pre-release-check.sh    # validator orchestrator; --strict fails on warnings
make test                         # local CI subset
```

(There is no `make release-check` target — verified 2026-12-17: exits 2 via the
catch-all rule; the script above is the real interface.)

## Manual Checklist

### Critical (MUST PASS)
- [ ] `make test-nasa` passes (NASA Power of 10)
- [ ] `make verify-install` passes (VM works)
- [ ] `make checkpoint MSG="pre-release"` succeeds
- [ ] No uncommitted changes (`git status`)
- [ ] All audit reports deleted
- [ ] No temp/test files in repo

### Important (SHOULD PASS)
- [ ] `make audit` passes (accountability)
- [ ] Documentation updated
- [ ] CHANGELOG.md updated
- [ ] Version bumped if needed

### Nice to Have
- [ ] Tests pass (if Docker available)
- [ ] README reflects changes
- [ ] Examples work

## Release Types

### Dev Branch Push
- Run: `./scripts/pre-release-check.sh` (plus `make test`)
- Commit message: Clear, descriptive
- Tag: Not required

### Main Branch Push (Production)
- Run: `./scripts/pre-release-check.sh --strict` (plus `make test`)
- Run: `make audit` (must pass)
- Tag: Required (v0.x.x)
- CHANGELOG: Required
- Documentation: Required

## Emergency Push

If you must push without full validation:

```bash
# Document why in commit message
git commit -m "EMERGENCY: [reason]

Skipped: [what was skipped]
Risk: [what could break]
Plan: [how to fix]"
```

## Rollback Plan

If push breaks something:

```bash
# Local rollback
make rollback-last

# Remote rollback (if pushed)
git revert HEAD
git push origin dev
```

## Post-Push Verification

After pushing:
1. Pull on another machine
2. Run `make install`
3. Run `make verify-install`
4. Confirm no errors

## Contact

If stuck: Open issue with:
- Output of `./scripts/pre-release-check.sh`
- Git log: `git log --oneline -5`
- Error messages
