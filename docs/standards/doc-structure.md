<!-- STATUS: active · PROMOTED: 2026-12-01 from dundore-homelab/docs/standards/doc-structure-2026-08-23.md (D13) · EXPIRES: 2027-06-01 -->

# Documentation structure law — tier-1 canon

Promoted to ahab 2026-12-01 because tier 1 owns env-agnostic law (BLUEPRINT § Portability: "if it
applies to every site, it belongs in ahab") and ahab's own doc tail rotted without it. The site-level
original, `../../dundore-homelab/docs/standards/doc-structure-2026-08-23.md`, remains that repo's law
of record; site repos point up to this file for the generic rules and keep only site specifics.

## 1. Layering (every repo converges on this shape)

- **Layer 0 — routers.** `README.md` (human door), `AGENTS.md` (machine door). Short, task-routed,
  no inlined reference material. A router that explains instead of routing is a defect.
- **Layer 1 — working depth.** The authority docs a task actually needs: blueprint/spec, binding
  rules, task guides, reference. One fact, one owner; everywhere else points.
- **Layer 2 — dated records.** Audits, probes, evidence, ledgers, session records — named with a
  date, frozen on write, never edited to look current, never cited as current status. They live in
  `docs/audits/`, `docs/evidence/`, `docs/state/`, or `docs/archive/`, not flat in `docs/`.

## 2. DRY contract

1. **Law** lives in exactly one canon file; other docs cite it, never restate it.
2. **Tasks** live in the work queue (helpdesk tickets / estate queue), never duplicated into prose.
3. **State** is one line + pointer; volatile facts live in derived, regenerable blocks only.
4. **Evidence** goes to `docs/` dated files verbatim; the citing doc keeps conclusion + pointer.
5. **Derived beats copied**: counts, target lists, and inventories come from commands, not prose.

## 3. Budgets (hard)

- Any line < 2000 chars (tool `Read` truncates at 2000 — an overlong line is invisible to agents).
- Items ≤ ~600 chars; file headers ≤ 3 lines.
- Entry routers stay short enough to read whole (ahab README ≤ ~90 lines; site budgets per site law).
- A budget without a gate is a suggestion: wire every budget into a gate script and state which
  gate enforces it (homelab: `bin/law-gate.sh`; ahab: the audit suite — see AUDIT_PLAN.md).

## 4. Honesty rules

- A doc states which of its own rules **no gate enforces** rather than implying full enforcement.
- Known-broken things are listed as "known not green — do not chase, do not cite as evidence".
- Frozen records stay frozen: correcting one means a new dated file, not an edit.
