---
name: verify
description: Check a code change before calling it done — static checks on the changed files, then the project's own build/typecheck/lint/tests. Use after implementing a fix or a feature, before reporting success, committing or opening a PR.
argument-hint: "[scope — the files or feature to check]"
---

# Verify

Automated checks only: never run the app in real conditions — the user tests it. Fix only what this change broke; pre-existing failures are reported, not fixed. After 3 failed attempts on one check, stop and report.

1. **Static** — syntax and imports of the changed files (`tsc --noEmit`, `node --check`, `sh -n`…).
2. **Checks** — what the project defines (`package.json` scripts, `Makefile`, CI config), in order: build · typecheck · lint · tests. Never invent a check it doesn't have.

A failure → fix, then start again from step 1.

## Output

```
🔎 Verification — ✓ static · ✓ build · ✓ typecheck · ✓ lint · ✓ tests
```

✗ with the failing output, `—` for a check the project doesn't have.
