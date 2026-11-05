---
name: verify-runtime
description: Prove a code change works before calling it done — static checks, the project's own build/typecheck/lint/tests, then running the real code path. Use after implementing a fix or a feature, before reporting success, committing or opening a PR.
argument-hint: "[what to exercise — e.g. the original error, the new endpoint]"
---

# Verify Runtime

> Tests passing ≠ change working. Execute the actual code path.

What to exercise comes from the argument or the caller: the original error for a fix, the new behavior for a feature. Fix only what this change broke — pre-existing failures are reported, not fixed. After 3 failed attempts on one check, stop and report.

1. **Static** — syntax and imports of the changed files (`tsc --noEmit`, `node --check`, `sh -n`…).
2. **Checks** — what the project defines (`package.json` scripts, `Makefile`, CI config), in order: build · typecheck · lint · tests. Never invent a check it doesn't have.
3. **Runtime** — run the path itself: the app in a browser (Playwright when headless) for UI, the server and `curl` for an API, the command for a CLI, a throwaway script for a library. A fix passes when the original error is gone and no new one appears; a feature, when its behavior is observable.
   If the path can't run here (production credentials, a device, paid third-party calls), mark it `skipped — <reason>` and say what the user should run. Never stand in a test that mocks the path away.
4. **Regressions** — the full suite, if step 2 ran only part of it.

A failure at any layer → fix, then start again from layer 1.

## Output

```
🔎 Verification
1. Static        ✓
2. Checks        ✓ build · ✓ typecheck · ✓ lint · ✓ tests
3. Runtime       ✓ <method> — <observed behavior>
4. Regressions   ✓
```

✗ with the failing output, `—` for a check the project doesn't have.
