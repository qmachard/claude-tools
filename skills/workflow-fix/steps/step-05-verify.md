# Step 05 — Verify

Prove the fix works through multi-layer verification. You are a skeptic — assume broken until proven.

## Rules
- NEVER declare success without RUNTIME verification (Layer 3)
- NEVER trust green tests alone (~20-40% still fail in production)
- Run the layers in order; 3b, 5 and 6 are conditional, the rest are mandatory
- Report each layer as one status line — no narration between them

## Verification Pyramid

### Layers 1-3 — Static, Automated, Runtime (CRITICAL)

Invoke the `verify-runtime` skill (Skill tool), with the original error path from `{error_analysis}` as what to exercise. It runs static checks, the project's build/typecheck/lint/tests, then the actual code path that triggered the error, and the full suite for regressions.

- Layer 3 must show the original error **gone** and no new error. A `skipped` runtime layer is not a pass for a fix: ask the user to run the reproduction (`AskUserQuestion`) before going on.
- **Fails** → return to step-03 or step-04

### Layer 3b — Adversarial Review (only if `{review_mode}`)
Without `-r`, skip this layer entirely — layer 3 already proved the fix at runtime.

With `-r`, launch `code-reviewer` (Agent, subagent_type: `code-reviewer`, **`run_in_background: false`**) to review the fix:
- Focus: does the fix introduce new bugs, security issues, or regressions?
- Check: is the fix minimal and focused, or does it have side effects?
- If findings with severity CRITICAL/HIGH → fix before proceeding

### Layer 4 — User Confirmation
- If not `{auto_mode}` → ask user to confirm fix works — **MUST use `AskUserQuestion`**

### Layer 5 — Reconcile Project Docs (only if the fix changes documented behavior)

Most fixes leave the docs untouched — run this **only when the root cause or fix reveals a decision the docs claim otherwise**: a documented architecture pattern/contract that was wrong or now changed, a documented user flow/behavior that shifted, or a documented requirement/AC that was invalid.

1. **Material change?** If the fix is purely internal (no documented behavior/decision affected) → skip silently.
2. **Locate docs** (skip a dimension whose doc is absent — never create one): Architecture → `docs/architecture.md` · UX → `docs/ux.md` / `docs/ux-design.md` / `docs/ux/*.md` · PRD → `docs/prd.md` / `docs/prd/*.md`.
3. **Draft surgical updates** — spawn the owning agent for each affected doc in parallel (distinct files, no conflict; never `git stash` / `git add .` — see [[feedback-git-parallel-agents]]): `team-architect` → architecture · `team-ux` → UX (UI fixes) · `team-pm` → PRD. Each produces a **minimal patch** (only what changed; preserve voice/structure/frontmatter — no rewrites).
4. **Confirm before persisting** (garde-fou — NEVER silent doc changes): present the proposed changes and **MUST use `AskUserQuestion` regardless of `{auto_mode}`** — "Apply" / "Skip". On Apply, write the edits (and stage the doc files if the fix is being committed).

### Layer 6 — Ship (worktree or PR mode only)
If (`{worktree_mode}` or `{pr_mode}`) and all previous layers passed, invoke the `ship` skill (Skill tool):
- `{pr_mode}` → `pr --kind fix --authorized` · `{worktree_mode}` only → `push --kind fix --authorized`
- Its input: `{files_modified}` (plus approved doc files from layer 5), `{error_analysis}`, `{selected_solution}` and the layer 3 runtime check — they feed the bug fix template (Le bug · La cause · Le correctif · Comment vérifier)
- Store the PR URL in `{pr_url}`

## Output

```
🔧 Fix verified

| Layer | Status |
|-------|--------|
| 1. Static analysis | ✓ |
| 2. Automated checks | ✓ |
| 3. Runtime execution | ✓ |
| 4. User confirmation | ✓ |

Files modified:
- path/file.ts — [what changed]

Root cause: [summary]
Fix: [summary]
[PR: {pr_url} — if pr_mode]
```

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.

## Workflow Complete
If all layers passed → report success. If failed → offer paths forward.
