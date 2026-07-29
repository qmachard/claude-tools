# claude-tools

Personal Claude Code development framework, distributed as a **plugin marketplace**.

One versioned source of truth for the agents and skills used across projects — locally
and in remote (cloud) sessions.

## Layout

The repository is **both the marketplace and the plugin**: there is no `plugins/`
subdirectory, and the marketplace entry uses `"source": "./"`.

```
claude-tools/
├── .claude-plugin/
│   ├── marketplace.json     # catalog
│   └── plugin.json          # plugin manifest
├── agents/                  # subagent definitions (*.md)
├── commands/                # flat slash-commands (*.md)
├── skills/                  # skills (<name>/SKILL.md)
├── workflows/               # workflow scripts (*.js)
├── hooks/hooks.json         # event hooks
├── rules/                   # staging area for rule text
└── scripts/validate.sh
```

## Install

### Globally, for every project on this machine

```bash
claude plugin marketplace add https://github.com/qmachard/claude-tools.git
claude plugin install dev-framework@claude-tools
```

This writes to `~/.claude/settings.json`. Refresh after a push with
`claude plugin update dev-framework@claude-tools`.

The repository is private and the marketplace is cloned over HTTPS, so wire your `gh`
token into git once — otherwise the clone fails with `Repository not found`, which is
what GitHub returns for a private repo when authentication didn't succeed:

```bash
gh auth setup-git
```

### Per project, including cloud sessions

A plugin enabled only in your user settings is **not** available in a cloud session: the
session VM is a fresh clone of the project and never sees `~/.claude/`. The project has
to declare the marketplace itself, in a committed `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "claude-tools": {
      "source": {
        "source": "git",
        "url": "https://github.com/qmachard/claude-tools.git"
      }
    }
  },
  "enabledPlugins": {
    "dev-framework@claude-tools": true
  }
}
```

Claude Code installs the plugin at session start. A cloud session can reach any
repository the connected GitHub account can see, so a private marketplace is fine.

The URL is spelled out rather than using the `owner/repo` shorthand on purpose: the
shorthand clones over SSH, and a cloud VM has none of your keys.

## Versioning

`plugin.json` deliberately carries **no `version` field**, so Claude Code falls back to
the git commit SHA and every push to `main` is picked up on the next
`claude plugin update`. Setting a version would freeze consumers until it is bumped by
hand.

## Add a component

Drop the file in and commit — with one exception.

- **Skill**: `skills/<name>/SKILL.md`. Nothing to declare; `marketplace.json` points at
  the `./skills` directory and new subdirectories are picked up automatically.
- **Agent**: `agents/<name>.md`, **and** add its path to the `agents` array in
  `marketplace.json`.

Two manifest quirks are worth knowing, both learned the hard way:

- `agents` accepts **file paths only** — `"./agents"` fails validation — hence the
  explicit list. `scripts/validate.sh` fails if it drifts from the folder.
- `skills` must point at the **containing directory**. Listing each skill directory
  instead makes the `name` in its `SKILL.md` frontmatter win over the folder name, which
  silently renames `workflow-apex` to `apex`.

Keep a skill's frontmatter `name` equal to its folder name; `validate.sh` warns when
they diverge.

## Validate

```bash
./scripts/validate.sh
```

Checks JSON syntax, that declared agents match the folder, skill structure, and runs
`claude plugin validate`. Enforced in CI on every push and pull request.
