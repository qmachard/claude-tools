---
name: update-prd
description: Reconcile PRD with actual implementation — stories created, code built, scope changes. Detect divergences and update the PRD to reflect reality.
argument-hint: '[docs/prd.md] [-a] [-e]'
---

# Update PRD — Reality-to-Doc Reconciliation

Scan stories, architecture, and codebase, compare against the PRD, surface divergences, and update the document. Because implementation reveals what planning missed.

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.

## Context

- PRD: !`ls docs/prd.md 2>/dev/null || echo "not found"`
- Architecture: !`ls docs/architecture.md 2>/dev/null || echo "not found"`
- Stories: !`ls docs/stories/ 2>/dev/null || echo "not found"`
- Working directory: !`pwd`
- Git state: !`git status --short | head -20`
- Recent changes: !`git log --oneline -10`

## Usage

```
/workflow-update-prd                          # Default: docs/prd.md
/workflow-update-prd docs/prd.md              # Explicit path
/workflow-update-prd -a                       # Auto mode
/workflow-update-prd -e                       # Economy mode (no subagents)
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Minimal confirmations, auto-approve non-breaking updates |
| `economy_mode` | `-e`, `--economy` | No subagents, direct analysis only |

## Why This Exists

PRDs rot once implementation starts:
- Stories reveal missing FRs (edge cases nobody planned)
- Architecture decisions change scope (added caching → new NFR)
- MVP boundaries shift (feature deferred, another prioritized)
- Success criteria need adjustment (original targets unrealistic)
- User journeys evolve (new user type emerged, flow simplified)
- NFRs proved wrong (200ms was impossible, settled for 500ms)

This skill detects those drifts and keeps the PRD honest.

## Sources of Truth

| Source | What it reveals |
|--------|----------------|
| **Stories/Epics** | Implemented capabilities, new FRs, scope changes |
| **Architecture doc** | Tech decisions that affect NFRs, new constraints |
| **Codebase** | Actually built features, real boundaries |
| **Git history** | What changed since last PRD update |

## Divergence Categories

| Category | What to detect |
|----------|---------------|
| **Scope** | MVP boundaries shifted, features deferred/added |
| **Functional Reqs** | New FRs from stories, FRs dropped, FRs modified |
| **Non-Functional Reqs** | NFR targets changed, new quality attributes |
| **User Journeys** | New user types, changed flows, removed journeys |
| **Success Criteria** | Metrics adjusted, new KPIs, dropped metrics |
| **Domain Reqs** | New compliance needs, regulatory changes |
| **Vision/Strategy** | Pivot, narrowed focus, expanded scope |

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-pm` | Story analysis, FR coverage, traceability validation | Scan, Compare, Validate |
| `team-architect` | NFR feasibility, technical constraint detection | Scan, Compare |

## State Variables

```
{prd_path}            - Path to PRD document
{prd_content}         - Current PRD content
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
