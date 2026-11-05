---
name: reproduce-bug
description: Pin down a bug's root cause before touching any code — evidence, reproduction through a failing test when possible, ranked hypotheses, root-cause table. Use when an error, crash, failing test, regression or unexpected behavior is reported, before proposing or writing a fix.
argument-hint: "<error message, stack trace or symptom>"
---

# Reproduce Bug

Investigate; don't fix. The only code you may add is the tracked `[DEBUG:` logs below.

1. **Evidence** — the full error and stack trace: files, lines, error type.
2. **Reproduce** — through a failing test or the project's own test command, never by running the app in real conditions: the user does that. A root cause never reproduced is a guess: label it so.
   When only the running app shows the bug → `references/log-technique.md`: add `[DEBUG:<kind>]` logs at entry, decision, transformation and async points, track each one, ask the user to run it and share the output, repeat until the output explains the failure. Never log secrets or PII.
3. **Hypotheses** — 3 to 5 causes, ranked, each with evidence for and against; test the cheapest first. `git log` / `git blame` the failing lines. When the impact crosses module boundaries, have `team-architect` map the dependencies around the failing code.
4. **Confirm** — unless the caller is in auto mode, ask the user for missing context and to confirm the root cause.

## Output

```
🐞 Root cause
| Error          | <type — message>          |
| Reproducible   | Yes / No (log technique)  |
| Steps          | <minimal repro>           |
| Root cause     | <cause>                   |
| Affected files | <files>                   |
| Scope          | isolated / widespread     |
| Debug logs     | none / <n> tracked        |
```

Tracked `[DEBUG:` logs must all be gone before the fix ships: `grep -rn "\[DEBUG:" .` comes back empty.
