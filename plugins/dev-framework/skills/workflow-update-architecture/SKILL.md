---
name: update-architecture
description: Reconcile architecture document with actual codebase. Detect divergences between planned and implemented architecture, then update the doc to reflect reality.
argument-hint: '[docs/architecture.md] [-a] [-e]'
---

# Update Architecture — Code-to-Doc Reconciliation

Scan the codebase, compare against the architecture document, surface divergences, and update the doc to match reality. Because implementation always drifts from the plan.

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.

## Context

- Architecture doc: !`ls docs/architecture.md 2>/dev/null || echo "not found"`
- Working directory: !`pwd`
- Git state: !`git status --short | head -20`
- Recent changes: !`git log --oneline -10`

## Usage

```
/update-architecture                          # Default: docs/architecture.md
/update-architecture docs/architecture.md     # Explicit path
/update-architecture -a                       # Auto mode
/update-architecture -e                       # Economy mode (no subagents)
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Minimal confirmations, auto-approve non-breaking updates |
| `economy_mode` | `-e`, `--economy` | No subagents, direct analysis only |

## Why This Exists

Architecture docs rot. During implementation:
- Libraries get swapped (planned Prisma, shipped Drizzle)
- Patterns evolve (planned REST, added tRPC for internal)
- Structure drifts (planned `src/services/`, actually `src/lib/`)
- New decisions emerge (caching layer nobody planned)
- Planned features get dropped or deferred

This skill detects those drifts and keeps the architecture doc honest.

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-architect` | Codebase scanning, pattern detection, divergence analysis | Scan, Compare |
| `team-pm` | Validates updated architecture still covers requirements | Validate |

## Divergence Categories

| Category | What to detect |
|----------|---------------|
| **Tech Stack** | Different libraries/versions than documented |
| **Patterns** | Naming, structure, formats that diverged |
| **Structure** | Directory layout differences |
| **Decisions** | New undocumented decisions, changed decisions |
| **Boundaries** | API/component/data boundaries that shifted |
| **Missing** | Planned but not implemented |
| **Emergent** | Implemented but not planned |

## State Variables

```
{arch_path}           - Path to architecture document
{arch_content}        - Current architecture document content
{divergences}         - Detected divergences list
{auto_mode}           - Boolean
{economy_mode}        - Boolean
```

## Workflow

```
step-00-init → step-01-scan → step-02-compare
  → step-03-update → step-04-validate
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
