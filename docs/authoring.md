# Authoring components

Components live at the repository root, which is also the plugin root. Skills, commands,
workflows and hooks are auto-discovered from their default directory — drop the file in,
validate, commit.

**Agents are the exception**: add the file to `agents/`, then add its path to the
`agents` array in `.claude-plugin/marketplace.json`. That list is what claude.ai reads to
show the inventory without cloning the repository. `scripts/validate.sh` fails if you
forget.

Skills need no manifest edit — `marketplace.json` declares the `./skills` directory once,
and new subdirectories are picked up automatically. Keep the frontmatter `name` matching
the folder name to avoid surprises: the two are used in different resolution paths.

Components are namespaced by the plugin name: a skill `code-review` is invoked as
`/dev-framework:code-review`, an agent `reviewer` appears as `dev-framework:reviewer`.

## Skill — `skills/<name>/SKILL.md`

```markdown
---
name: code-review
description: Review the working diff for security, logic and clean-code issues.
---

Instructions for Claude...
```

`description` is what decides whether Claude auto-invokes the skill — write it as a
trigger, not as a title. Supporting files (`reference.md`, `scripts/`) go next to
`SKILL.md`.

Multi-step workflows use a `steps/` folder with one file per step, referenced from
`SKILL.md`.

## Agent — `agents/<name>.md`

```markdown
---
name: reviewer
description: Expert code reviewer. Use when reviewing changes for security or logic.
tools: Read, Grep, Glob
model: sonnet
---

System prompt for the agent...
```

Omit `tools` to inherit everything. `model` accepts `haiku`, `sonnet`, `opus`, or
`inherit`.

## Command — `commands/<name>.md`

A flat markdown file — a prompt template, no frontmatter required. Use a skill instead
when the behaviour needs supporting files or multiple steps.

## Workflow — `workflows/<name>.js`

A workflow script starting with an `export const meta = {...}` literal. See the
`Workflow` tool reference for the available hooks (`agent`, `parallel`, `pipeline`,
`phase`).

## Hook — `hooks/hooks.json`

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "\"${CLAUDE_PLUGIN_ROOT}\"/scripts/format.sh"
          }
        ]
      }
    ]
  }
}
```

Rules that matter:

- Always reference plugin files through `${CLAUDE_PLUGIN_ROOT}`. Relative paths resolve
  against the user's cwd, not the plugin, and absolute paths break on other machines.
- Scripts must be executable (`chmod +x`) and carry a shebang.
- Event names are case-sensitive: `PostToolUse`, not `postToolUse`.

## Rule — `rules/<name>.md`

Plain markdown, no frontmatter. Not a native Claude Code component: rules are pulled in
by an `@` import from the host project's `CLAUDE.md`. See
[install.md](install.md#shared-rules).

## Before committing

```bash
./scripts/validate.sh
```

Plugins are copied into a cache at install time, so a component can never reference a
path outside its plugin directory (`../shared`). Duplicate the file or use a symlink.
