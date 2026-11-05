---
name: reconcile-docs
description: Bring the project's PRD, architecture and UX docs back in line with what was actually built — surgical patches drafted by the owning agents, applied only after the user approves. Use after a change that swapped a library, added a pattern, endpoint or data model, changed a user flow, or reshaped product scope.
argument-hint: "[diff range]"
---

# Reconcile Docs

Implementation drifts from the plan; carry the decisions back into the docs while the context is fresh.

1. **Decisions** — from the conversation and the diff, keep only what deviates from or extends the docs:
   - **Architecture** — library swapped, new pattern, structural move, new endpoint or data model, shifted boundary, unplanned caching/perf/security decision.
   - **UX** (UI work) — a flow, screen, component, state or interaction that differs from the spec.
   - **Product** — a feature dropped, deferred, added or reshaped; acceptance criteria that changed.

   Nothing material → `Docs: no reconciliation needed`, stop.
2. **Docs** — architecture: `docs/architecture.md` · UX: `docs/ux.md`, `docs/ux-design.md`, `docs/ux/*.md` · PRD: `docs/prd.md`, `docs/prd/*.md`. Never create one that doesn't exist.
3. **Draft** — in parallel, one owner per doc that has decisions: `team-architect` · `team-ux` · `team-pm` (or draft them yourself without those agents). Patches are surgical: only what changed, voice and structure kept, drops and deferrals recorded explicitly. Parallel drafters never `git stash`.
4. **Gate** — show the changes per file and ask, **even in auto mode**: Apply all · Apply selected · Skip.
5. **Apply** the approved edits; the caller commits them with the rest.

## Output

```
📚 Docs — <n> file(s) updated: <paths> | no reconciliation needed | skipped by user
```
