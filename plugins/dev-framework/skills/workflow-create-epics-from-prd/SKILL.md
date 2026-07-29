---
name: create-epics-from-prd
description: Decompose PRD into full epic/story breakdown. Outputs local markdown files or GitHub issues. Supports editing existing epics/stories.
argument-hint: <prd-path> [-a] [-e] [--edit]
---

# Create Epics & Stories — Requirements Decomposition Workflow

Decompose PRD requirements into user-value epics and implementable stories. Output as local files or GitHub issues.

## Interactive Stops (CRITICAL — overrides permission mode)

When `{auto_mode}` is **false**, every confirmation, clarification, or choice point in this workflow **MUST** be performed by calling the `AskUserQuestion` tool — never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user input, **even when permission mode is `bypassPermissions`**. Plain text prompts do NOT stop in bypass mode — Claude will silently continue.
- This rule applies to every step instruction containing: "ask user", "ask the user", "present and ask", "present (unless `{auto_mode}`)", "wait for confirmation", "wait for user confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, edit/overwrite confirmations.
- In `{auto_mode}` (when true): skip the question and apply the documented default — do not call `AskUserQuestion`.
- Garde-fous marked "NEVER" (push, overwrite, auto-commit, silent doc changes) MUST use `AskUserQuestion` regardless of `{auto_mode}` value.

## Context

- Project config: !`cat .claude/project.json 2>/dev/null || echo "no project config"`
- Working directory: !`pwd`
- Existing epics: !`ls docs/epics.md 2>/dev/null || echo "none"`

## Usage

```
/create-epics-and-stories docs/prd.md                    # Local output
/create-epics-and-stories docs/prd.md -a                 # Auto mode
/create-epics-and-stories docs/prd.md -e                 # Economy mode
/create-epics-and-stories --edit                          # Edit existing epics/stories
/create-epics-and-stories --edit --stories                # Jump to story editing
```

## Flags

| Flag | Trigger | Description |
|------|---------|-------------|
| `auto_mode` | `-a`, `--auto` | Minimal confirmations, auto-approve steps |
| `economy_mode` | `-e`, `--economy` | No subagents, direct tools only |
| `edit_mode` | `--edit` | Edit existing epics/stories instead of creating |
| `stories_only` | `--stories` | Jump directly to story editing (with `--edit`) |

## Output Target

Detected automatically from `.claude/project.json`:

- **GitHub mode**: If `project.json` has `github.owner` and `github.repo` → create GitHub issues
- **Local mode**: Otherwise → create local markdown files in `{stories_folder}`

### Project Config (for GitHub mode)

`.claude/project.json` at project root:

```json
{
  "github": {
    "owner": "user-or-org",
    "repo": "repo-name"
  }
}
```

## Input Documents

The skill searches for prerequisite documents:

| Document | Required | Search patterns |
|----------|----------|----------------|
| PRD | Yes | Argument path, `docs/prd.md`, `docs/prd/*.md` |
| Architecture | No | `docs/architecture.md`, `docs/architecture/*.md` |
| UX Design | No | `docs/ux.md`, `docs/ux-design.md`, `docs/ux/*.md` |

## Output Artifacts

| Artifact | Local mode | GitHub mode |
|----------|-----------|-------------|
| Epics document | `docs/epics.md` | `docs/epics.md` + epic issues |
| Story files | `docs/stories/story-N.M-title.md` | GitHub issues (sub-issues of epics) |
| Sprint status | `docs/sprint-status.yaml` | `docs/sprint-status.yaml` (with issue numbers) |

## Team Agents

| Agent | Role | Used in |
|-------|------|---------|
| `team-pm` | Story quality, AC review, FR coverage | Design epics, Create stories, Validate |
| `team-architect` | Technical feasibility, dependencies | Design epics, Validate |
| `gh-issue` | Create/read/update GitHub issues | Create stories (GitHub), Edit |

## State Variables

```
{prd_path}            - Path to PRD document
{output_target}       - "local" or "github"
{github_config}       - Owner/repo from project.json (if github)
{output_file}         - Path to epics.md
{stories_folder}      - Path to stories directory
{requirements}        - Extracted FRs, NFRs, additional
{epics}               - Designed epic structure
{auto_mode}           - Boolean
{economy_mode}        - Boolean
{edit_mode}           - Boolean
{stories_only}        - Boolean
```

## Workflow

### Create Mode (default)

```
step-00-init → step-01-validate → step-02-design-epics
  → step-03-create-stories → step-04-validate
```

### Edit Mode (`--edit`)

```
step-00-init → step-02b-edit-epics → step-03b-edit-stories
```

### Edit Stories Only (`--edit --stories`)

```
step-00-init → step-03b-edit-stories
```

## Entry Point

**Complete ALL steps in sequence. User feedback is applied within the current step, then continue to the next. NEVER exit early.**

Load and execute `steps/step-00-init.md`
