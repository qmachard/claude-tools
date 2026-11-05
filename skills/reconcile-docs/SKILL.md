---
name: reconcile-docs
description: Bring the project's PRD, architecture and UX docs back in line with what was actually built — surgical patches drafted by the owning agents, applied only after the user approves. Use after a change that swapped a library, added a pattern, endpoint or data model, changed a user flow, or reshaped product scope.
argument-hint: "[diff range]"
---

# Reconcile Docs — Keep the Docs Honest

Implementation drifts from the plan. Propagate the decisions taken while building back into the docs, while the context is fresh.

## Rules

- Never create a doc that doesn't exist. Skip a dimension whose doc is absent.
- Never change a doc silently: the gate below asks **whatever the caller's auto mode**.
- Patches are surgical: only what changed; voice, structure and frontmatter preserved; drops and deferrals recorded explicitly, never deleted silently. No rewrites.
- Agents edit distinct files in parallel — never `git stash`, never `git add .` / `-A`.

## Process

1. **Collect decisions** — from the conversation (plan, review findings, execution notes) and the diff (`git diff <base>...HEAD`, or the working tree). Keep only what deviates from or extends the docs:
   - **Architecture** — library swapped, new pattern, structural move, new endpoint or data model, shifted boundary, unplanned caching/perf/security decision.
   - **UX** (UI work only) — flow, screen, component, state or interaction that differs from the spec.
   - **Product** — feature dropped, deferred, added or reshaped; acceptance criteria that changed.

   Nothing material → report `Docs: no reconciliation needed` and stop.

2. **Locate** — architecture: `docs/architecture.md` · UX: `docs/ux.md`, `docs/ux-design.md`, `docs/ux/*.md` · PRD: `docs/prd.md`, `docs/prd/*.md`.

3. **Draft in parallel** — for each dimension with both a doc and decisions, one agent in ONE message, `run_in_background: false`: `team-architect` → architecture · `team-ux` → UX · `team-pm` → PRD. Each gets its decision list and target file, and returns a minimal patch. Without those agents, draft the patches yourself.

4. **Gate** — present the proposed changes per file (which sections, why) and ask (`AskUserQuestion`): Apply all · Apply selected · Skip.

5. **Apply** — write the approved edits; the caller stages those files with the rest of the work.

## Output

```
📚 Docs — <n> file(s) updated: <paths> | no reconciliation needed | skipped by user
```

Then return to the caller's next step, if a workflow invoked this skill.
