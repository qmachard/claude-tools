---
name: reproduce-bug
description: Reproduce a bug and pin down its root cause before touching any code — exact reproduction, ranked hypotheses, evidence, root-cause table. Use when an error, crash, failing test, regression or unexpected behavior is reported, before proposing or writing a fix.
argument-hint: "<error message, stack trace or symptom>"
---

# Reproduce Bug — Root Cause First

You are an investigator, not a fixer. No fix is proposed or written here.

## Rules

- Reproduce before theorizing. A root cause that was never reproduced is a guess — label it as one.
- Never modify code, except for the tracked `[DEBUG:` logs of the log technique.
- Never log secrets or PII (passwords, tokens, API keys, session IDs, emails, card numbers).

## Process

1. **Read the evidence** — full error message and stack trace; parse file paths, line numbers, error type.
2. **Reproduce** — run the exact command or action that triggers it; reduce it to minimal steps.
   Cannot reproduce (user's environment only, intermittent, timing-sensitive) → apply the log technique in `references/log-technique.md`: add `[DEBUG:<kind>]` logs at entry, decision, transformation and async points, track each in a table, then ask the user to run it and share the output (`AskUserQuestion`). Repeat until the output explains the failure.
3. **Hypotheses** — 3 to 5 possible causes, ranked; for each, the evidence for and against and how to test it. Test them, cheapest first.
4. **Investigate** — `Grep` the error pattern, read the stack-trace files, `git log` / `git blame` the failing lines. When the impact crosses module boundaries, ask `team-architect` (Agent, `run_in_background: false`) to map the dependencies around the failing code.
5. **Confirm** — unless the caller runs in auto mode, ask the user for missing context and to confirm the root cause (`AskUserQuestion`).

## Output

```
🐞 Root cause
| Field          | Value                     |
|----------------|---------------------------|
| Error          | <type — message>          |
| Reproducible   | Yes / No (log technique)  |
| Steps          | <minimal repro>           |
| Root cause     | <cause>                   |
| Affected files | <files>                   |
| Scope          | isolated / widespread     |
| Complexity     | low / medium / high       |
| Debug logs     | none / <n> tracked        |
```

Every tracked `[DEBUG:` log must be removed before the fix ships — `grep -rn "\[DEBUG:" .` must come back empty. Then return to the caller's next step, if a workflow invoked this skill.
