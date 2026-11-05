---
name: adversarial-review
description: Adversarial review of a diff — security, logic, clean code and framework reviewers whose findings get verified, then resolution of the real ones. Use only when the user explicitly asks for a review or a second pass (e.g. `-x`, `-r`, "fais une review"); never by default after writing code.
argument-hint: "[--auto] [--economy] [--teams] [diff range]"
---

# Adversarial Review — Find, Verify, Resolve

Re-reading your own work is off by default: write it right the first time. This skill runs because someone asked for a second pass.

## Arguments

- diff range — default `git diff <base>...HEAD`, or the working tree when there is no branch. Review the **diff**, not the codebase.
- `--auto` — fix the Real CRITICAL/HIGH findings without asking.
- `--economy` — no agents: self-review with the checklist below.
- `--teams` — run the reviewers and verifiers with the `Workflow` tool (`references/workflow.md`). Only with this flag: it is the user's explicit opt-in.

## Rules

- Security is never skipped once this skill runs.
- A finding is anchored to a file and line, with a concrete failure scenario — otherwise it is Noise.
- Never dismiss a finding without a reason; never auto-fix a Noise or Uncertain one.

## 1. Review

Dimensions: **security** (OWASP top 10, injection, input validation, auth/authz, secrets) · **logic** (races, null handling, boundaries, error paths) · **clean code** (naming, duplication, existing patterns) · **framework** (only when detected — e.g. React/Next.js: SSR/CSR, hook rules, rendering cost).

| Mode | How |
|---|---|
| Default | One reviewer per dimension (Agent, `subagent_type: code-reviewer` when installed, general-purpose otherwise), all in ONE message, each with `run_in_background: false`. Then re-read the code at each finding yourself to classify it. |
| `--teams` | `references/workflow.md` — each finding is verified by an independent agent trying to refute it. |
| `--economy` | Checklist: no injection · inputs validated · auth checks in place · no race · errors handled · no hardcoded secret. |

```
| # | Severity | Validity | File:Line | Finding |
|---|----------|----------|-----------|---------|
| 1 | CRITICAL/HIGH/MEDIUM/LOW | Real/Noise/Uncertain | path:L42 | <one line> |
```

## 2. Resolve

1. No Real finding → report and stop.
2. Ask (`AskUserQuestion`; with `--auto`, take "critical only"): fix all Real · walk through each · critical only · skip.
3. For each chosen finding: read → fix → mark resolved.
4. Re-run the `verify-runtime` skill on the result.

## Output

```
🛡 Review — <n> findings: <n> Real · <n> Noise · <n> Uncertain
✅ Resolved: <n>   ⏭ Skipped: <n>
```

Then return to the caller's next step, if a workflow invoked this skill.
