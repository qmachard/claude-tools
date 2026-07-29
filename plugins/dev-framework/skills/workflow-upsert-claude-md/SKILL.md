---
name: upsert-claude-md
description: Create or update CLAUDE.md from project docs (PRD, architecture, stories). Extracts conventions, patterns, tech stack, and rules into actionable Claude Code instructions.
argument-hint: '[-a] [-e]'
---

# Upsert CLAUDE.md — Project Instructions for Claude Code

Synthesize project documentation into a CLAUDE.md file that gives Claude Code the context it needs to work effectively on this project. Creates if missing, updates if exists.

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.

## Context

- Working directory: !`pwd`
- Existing CLAUDE.md: !`ls CLAUDE.md 2>/dev/null || echo "none"`
- Project docs: !`ls docs/*.md 2>/dev/null || echo "none"`
- Package manager: !`ls package.json Cargo.toml go.mod requirements.txt pyproject.toml 2>/dev/null || echo "none detected"`

## Usage

```
/workflow-upsert-claude-md                    # Auto-detect docs, create/update
/workflow-upsert-claude-md -a                 # Auto mode
/workflow-upsert-claude-md -e                 # Economy mode (no subagents)
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Minimal confirmations, auto-approve sections |
| `economy_mode` | `-e`, `--economy` | No subagents, direct analysis only |

## Why This Exists

Claude Code reads CLAUDE.md at the start of every conversation. A good CLAUDE.md means:
- No repeated explanations of project conventions
- Consistent code style across conversations
- Correct tool usage (right package manager, test runner, etc.)
- Awareness of project structure and boundaries
- Domain-specific rules respected automatically

Without it, every conversation starts from zero.

## What CLAUDE.md Should Contain

**Actionable instructions**, not documentation. Claude Code needs to know:
- How to build, test, lint, run the project (commands)
- Tech stack and versions (what's actually used)
- Naming conventions and patterns (how to write code here)
- Project structure (where things go)
- Domain rules (compliance, constraints)
- Common pitfalls (things that break if done wrong)

**What it should NOT contain:**
- Full PRD content (that's in docs/)
- Architecture rationale (that's in docs/)
- Story details (that's in docs/ or GitHub)
- Anything that changes frequently (use docs for that)

## Sources of Truth

| Source | What to extract |
|--------|----------------|
| **Architecture doc** | Tech stack, patterns, naming, structure, decisions |
| **PRD** | Domain constraints, compliance rules, user types |
| **package.json / config files** | Actual commands, dependencies, scripts |
| **Codebase** | Real patterns, real structure (validate docs) |
| **Existing CLAUDE.md** | Preserve manual additions, user customizations |

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-architect` | Pattern extraction, convention validation | Scan, Generate |

## State Variables

```
{has_existing}        - Boolean: CLAUDE.md already exists
{sources}             - Discovered documentation sources
{auto_mode}           - Boolean
{economy_mode}        - Boolean
```

## Workflow

```
step-00-init → step-01-scan → step-02-generate → step-03-validate
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
