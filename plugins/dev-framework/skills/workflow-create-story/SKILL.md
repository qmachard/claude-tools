---
name: create-story
description: Create a single epic, story, or bug from a user prompt. Searches PRD/architecture for context, drafts collaboratively, outputs to file or GitHub issue.
argument-hint: '<prompt> [-a] [-e]'
---

# Create Story — Targeted Epic/Story/Bug Creation

Create a single work item from a user prompt. Searches existing docs (PRD, architecture, epics) for related context, drafts collaboratively with the user, and outputs to a local file or GitHub issue.

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.

## Context

- Working directory: !`pwd`
- PRD: !`ls docs/prd.md 2>/dev/null || echo "none"`
- Architecture: !`ls docs/architecture.md 2>/dev/null || echo "none"`
- Epics: !`ls docs/epics.md 2>/dev/null || echo "none"`
- Stories: !`ls docs/stories/ 2>/dev/null | head -5`
- GitHub config: !`cat .claude/project.json 2>/dev/null || echo "none"`

## Usage

```
/workflow-create-story add user avatar upload              # Create a story
/workflow-create-story epic: notification system            # Create an epic
/workflow-create-story bug: login fails on Safari           # Bug story
/workflow-create-story add CSV export to dashboard -a       # Auto mode
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Minimal confirmations, auto-approve draft |
| `economy_mode` | `-e`, `--economy` | No subagents, direct analysis only |

## Type Detection

Infer from the prompt and existing docs — the user should NOT have to specify the type:
- **Epic** if the prompt describes a large feature area with no existing epic covering it
- **Story** if it fits within an existing epic or is a focused, single-dev task
- **Bug** if the prompt describes something broken (explicit `bug:` / `fix:` prefix also accepted)
- When ambiguous: check existing epics — if a matching epic exists, default to story under that epic; if not, suggest epic and confirm with user

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-pm` | FR matching, AC quality, story structure | Context, Draft |
| `team-architect` | Technical guidance, dev notes | Context |

## State Variables

```
{type}                - epic / story / bug
{subject}             - What to create (from prompt)
{context}             - Related FRs, journeys, patterns found
{draft}               - Generated work item content
{output_target}       - local / github
{auto_mode}           - Boolean
{economy_mode}        - Boolean
```

## Workflow

```
step-00-init → step-01-context → step-02-draft → step-03-output
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
