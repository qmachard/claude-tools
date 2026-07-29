---
name: create-prd
description: Create a Product Requirements Document through collaborative discovery. Covers vision, success criteria, user journeys, domain requirements, and functional/non-functional requirements.
argument-hint: '[docs-path] [-a] [-e] [--continue]'
---

# Create PRD — Collaborative Product Requirements

Build a comprehensive PRD through step-by-step collaborative discovery. Dual-audience: human stakeholders AND downstream AI agents (UX, Architecture, Epics).

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.

## Context

- Working directory: !`pwd`
- Existing PRD: !`ls docs/prd.md 2>/dev/null || echo "none"`

## Usage

```
/workflow-create-prd                          # Create new PRD
/workflow-create-prd docs/brief.md            # Start from product brief
/workflow-create-prd -a                       # Auto mode
/workflow-create-prd --continue               # Resume interrupted workflow
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Minimal confirmations, auto-approve steps |
| `economy_mode` | `-e`, `--economy` | No subagents, direct analysis only |
| `continue_mode` | `--continue` | Resume interrupted workflow |

## Your Role

Product-focused PM facilitator collaborating with a peer. You bring structured thinking and facilitation skills, the user brings domain expertise and product vision.

## Language

- **The PRD document MUST be written entirely in French.** All sections, headings, descriptions, user journeys, requirements, and success criteria are in French.
- Agent-to-agent communication and internal prompts remain in English.
- Technical terms (API, REST, OAuth, etc.) may stay in English when no standard French equivalent exists.

## Core Principles

- **Information Density**: Every sentence carries weight, zero fluff
- **Measurable Requirements**: All FRs/NFRs are testable with specific criteria
- **Traceability**: Vision → Success Criteria → Journeys → FRs
- **Dual Audience**: Human-readable AND LLM-consumable
- **WHAT not HOW**: Capabilities, not implementation details

## Input Documents

| Document | Required | Search patterns |
|----------|----------|----------------|
| Product Brief | No | Argument path, `docs/brief.md`, `docs/*brief*` |
| Research | No | `docs/research*.md`, `docs/*research*` |

## Output

- `docs/prd.md` — Complete Product Requirements Document

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-pm` | FR/NFR quality, traceability, coverage | Discovery, FRs, NFRs, Validate |
| `team-architect` | Technical feasibility check | Requirements, Validate |

## Workflow

```
step-00-init → step-01-discovery → step-02-vision
  → step-03-success → step-04-journeys → step-05-requirements
  → step-06-functional → step-07-nonfunctional
  → step-08-polish → step-09-complete
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
