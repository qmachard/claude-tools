---
name: create-architecture
description: Create architecture decision document through collaborative discovery. Covers tech stack, patterns, project structure, and validation for AI-agent-consistent implementation.
argument-hint: <prd-path> [-a] [-e] [--continue]
---

# Create Architecture — Collaborative Architecture Design

Build a comprehensive architecture decision document through step-by-step collaborative discovery with the user. Ensures AI agents implement consistently.

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.

## Context

- Working directory: !`pwd`
- Existing architecture: !`ls docs/architecture.md 2>/dev/null || echo "none"`

## Usage

```
/create-architecture docs/prd.md              # Start from PRD
/create-architecture docs/prd.md -a           # Auto mode
/create-architecture docs/prd.md -e           # Economy mode
/create-architecture --continue               # Resume existing workflow
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Minimal confirmations, auto-approve steps |
| `economy_mode` | `-e`, `--economy` | No subagents, direct analysis only |
| `continue_mode` | `--continue` | Resume existing architecture workflow |

## Your Role

Architectural facilitator collaborating with a peer. Partnership, not client-vendor. You bring structured thinking and architectural knowledge, the user brings domain expertise and product vision.

## Input Documents

| Document | Required | Search patterns |
|----------|----------|----------------|
| PRD | Yes | Argument path, `docs/prd.md`, `docs/prd/*.md` |
| UX Design | No | `docs/ux.md`, `docs/ux-design.md`, `docs/ux/*.md` |
| Research | No | `docs/research*.md`, `docs/*research*` |
| Epics | No | `docs/epics.md` |

## Output

- `docs/architecture.md` — Complete architecture decision document

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-architect` | Technical feasibility, decision validation, structure review | Decisions, Patterns, Validate |
| `team-pm` | Requirements coverage verification | Context, Validate |

## State Variables

```
{prd_path}            - Path to PRD document
{input_documents}     - All discovered input documents
{output_file}         - docs/architecture.md
{auto_mode}           - Boolean
{economy_mode}        - Boolean
{continue_mode}       - Boolean
```

## Workflow

### Create Mode (default)

```
step-00-init → step-01-context → step-02-starter
  → step-03-decisions → step-04-patterns
  → step-05-structure → step-06-validate → step-07-complete
```

### Continue Mode (`--continue`)

```
step-00-init → step-00b-continue → [resume at appropriate step]
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
