---
name: adversarial-review
description: Adversarial review of a diff — security, logic, clean code and framework reviewers whose findings get verified, then resolution of the real ones. Use only when the user explicitly asks for a review or a second pass (e.g. `-x`, `-r`, "fais une review"); never by default after writing code.
argument-hint: "[--auto] [--economy] [--teams] [diff range]"
---

# Adversarial Review

Off by default — this runs because someone asked for a second pass. Review the **diff** (`git diff <base>...HEAD`, or the working tree), not the codebase.

- `--auto` — fix the Real CRITICAL/HIGH findings without asking.
- `--economy` — no agents: self-review against the checklist below.
- `--teams` — reviewers and verifiers through the `Workflow` tool (`references/workflow.md`); the flag is the user's opt-in.

## 1. Review

Dimensions — **security** is never skipped: OWASP top 10, injection, input validation, auth/authz, secrets · **logic**: races, null handling, boundaries, error paths · **clean code**: naming, duplication, existing patterns · **framework**, when detected (React/Next.js: SSR/CSR, hook rules, rendering cost).

- Default: one reviewer per dimension, in parallel — `code-reviewer` when installed, general-purpose otherwise. Then read the code at each finding yourself to classify it.
- `--teams`: each finding is verified by an independent agent trying to refute it.
- `--economy` checklist: no injection · inputs validated · auth checks in place · no race · errors handled · no hardcoded secret.

A finding needs a file, a line and a concrete failure scenario; otherwise it is Noise.

```
| # | Severity | Validity | File:Line | Finding |
|---|----------|----------|-----------|---------|
| 1 | CRITICAL/HIGH/MEDIUM/LOW | Real/Noise/Uncertain | path:L42 | <one line> |
```

## 2. Resolve

No Real finding → report and stop. Otherwise ask: fix all Real · walk through each · critical only · skip (`--auto` takes critical only). Never auto-fix a Noise or Uncertain finding. Fix the chosen ones, then run `verify-runtime` again.

## Output

```
🛡 Review — <n> findings: <n> Real · <n> Noise · <n> Uncertain
✅ Resolved: <n>   ⏭ Skipped: <n>
```
