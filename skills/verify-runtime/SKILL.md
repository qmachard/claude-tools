---
name: verify-runtime
description: Prove a code change works before calling it done — static checks, the project's own build/typecheck/lint/tests, then running the real code path. Use after implementing a fix or a feature, before reporting success, committing or opening a PR.
argument-hint: "[what to exercise — e.g. the original error, the new endpoint]"
---

# Verify Runtime — Prove It Works

> Tests passing ≠ change working. Execute the actual code path.

Assume broken until proven. The argument, or the caller's context, says what to exercise: the original error for a fix, the new behavior for a feature.

## Rules

- NEVER claim a check passes when it doesn't, and never report a layer you did not run.
- Fix only what this change broke. Pre-existing failures are reported, not fixed.
- Max 3 fix attempts per failing check — then stop and report, or ask through `AskUserQuestion` when the user is in the loop.
- One status line per layer — no narration between them.

## Layers

### 1. Static

Syntax, imports, obvious typos on the changed files (`node --check`, `python -m py_compile`, `sh -n`, the language's equivalent).

### 2. Automated checks

Discover what the project actually has — `package.json` scripts, `Makefile`, `pyproject.toml`, CI config — and run it, in order: build · typecheck · lint · tests. Skip a check the project doesn't define; never invent one.

A failure → fix, then rerun from layer 1.

### 3. Runtime (CRITICAL)

Run the code path the change is about:

| Change | How |
|---|---|
| Frontend | Start the app, trigger the action in a browser (Playwright when headless) |
| Backend / API | Start the server, call the endpoint with `curl` |
| CLI / script | Run the command with realistic input |
| Library | Call it from a throwaway script |

For a fix: the original error must be gone, and no new one may appear. For a feature: the new behavior must be observable.

When the path genuinely cannot run here (needs production credentials, a device, paid third-party calls), mark the layer `skipped — <reason>` and say what the user should run. Never fake it with a test that mocks the path away.

A failure → back to the implementation; rerun from layer 1.

### 4. Regressions

The full test suite once more, if layer 2 ran only a subset.

## Output

```
🔎 Verification
1. Static        ✓
2. Checks        ✓ build · ✓ typecheck · ✓ lint · ✓ tests
3. Runtime       ✓ <method> — <observed behavior>
4. Regressions   ✓
```

Use ✗ with the failing output, or `—` for a check the project doesn't have. Then return to the caller's next step, if a workflow invoked this skill.
