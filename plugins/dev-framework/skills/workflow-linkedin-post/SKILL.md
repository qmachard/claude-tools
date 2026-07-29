---
name: workflow-linkedin-post
description: Write a LinkedIn post from a brief — hook, draft, critique, output. Supports series context and tone rules.
argument-hint: <brief-file-or-inline> [-s <series-file>] [-a] [-c]
---

# LinkedIn Post — Writing Workflow

Write a single LinkedIn post end-to-end: load brief, draft, critique, output.

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.

## Usage

```
/linkedin-post brief.md                        # Post from a brief file
/linkedin-post brief.md -s series.md           # With explicit series context file
/linkedin-post brief.md -a                     # Auto mode — no confirmation prompts
/linkedin-post brief.md -c                     # Copy final post to clipboard
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `series_file` | `-s <file>` | Explicit path to the series context file |
| `auto_mode` | `-a`, `--auto` | Skip confirmation prompts |
| `copy_mode` | `-c`, `--copy` | Copy final post to clipboard via /copy |

## Brief Format

The brief can be a markdown file or inline text. The workflow infers:
- **Angle / subject** — what the post is about
- **Arc position** — where it sits in the series (post N of M)
- **Key points** — 2–4 concrete ideas to develop
- **Hook direction** — counter-intuitive angle or provocative opening
- **Credits** — tools, methods, or people to mention

## Series Context

A series file (markdown) that defines:
- Target audience
- Narrative arc (progression across posts)
- Tone and style rules
- Constraints (no offer to sell, end with open question, etc.)

If no `-s` flag is given, the skill auto-detects a `series.md` or `context.md` in the same directory as the brief.

## State Variables

```
{brief_path}       - Path to brief file (or "inline")
{brief_content}    - Raw brief content
{series_path}         - Path to series context file (if found)
{series_content}      - Raw series content
{series_arc}          - Narrative arc / progression statement
{series_sequence}     - Ordered post list with subjects and statuses
{series_tone_rules}   - Tone and style rules specific to this series
{series_constraints}  - Hard constraints (no offer, post count, etc.)
{series_example}      - Reference post for tone/rhythm calibration
{post_angle}       - Extracted post angle
{arc_position}     - Post N of M in series
{key_points}       - Extracted key points
{hook_draft}       - Draft hook line(s)
{post_draft}       - Full draft post
{auto_mode}        - Boolean
{copy_mode}        - Boolean
```

## Workflow

```
step-00-init → step-01-brief → step-02-draft → step-03-critique → step-04-output
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
