# claude-tools

Personal Claude Code development framework, distributed as a **plugin marketplace**.

One versioned source of truth for the agents, skills, workflows and hooks used across
every project — locally and in remote (cloud) Claude Code sessions.

## Layout

The repository is **both the marketplace and the plugin** — there is no `plugins/`
subdirectory.

```
claude-tools/
├── .claude-plugin/
│   ├── marketplace.json          # marketplace catalog, source: "./"
│   └── plugin.json               # plugin manifest
├── agents/                       # subagent definitions (*.md)
├── commands/                     # flat slash-commands (*.md)
├── skills/                       # skills (<name>/SKILL.md)
├── workflows/                    # workflow scripts (*.js)
├── hooks/hooks.json              # event hooks
├── rules/                        # staging area for rule text
├── docs/
│   ├── install.md                # local and remote setup
│   └── authoring.md              # how to add a component
└── scripts/
    ├── install.sh                # declare the marketplace in a host project
    └── validate.sh               # local validation
```

### Why the plugin sits at the repository root

With the plugin under `plugins/dev-framework/`, claude.ai read `marketplace.json` but
never descended into the subdirectory: the plugin appeared in the settings UI with **no
skills and no agents**, and its agents were genuinely absent from cloud sessions. Local
installs were unaffected, because the CLI clones the whole repository.

Collapsing the two roots fixes it, and has a second effect: paths in a marketplace entry
resolve from the *marketplace* root, so `./agents/*.md` is now valid there. That is why
the entry can list its agents — declaring them under the old layout silently loaded zero
agents.

The two component fields behave differently:

- `agents` takes **file paths, not a directory** (`"./agents"` fails validation), so
  every agent is listed. `scripts/validate.sh` fails if the list drifts from the folder.
- `skills` takes the **containing directory** (`"./skills"`), and that matters: pointing
  at each skill directory instead makes the `name` in its `SKILL.md` frontmatter win over
  the folder name, which would turn `workflow-apex` into `apex`.

Commands, workflows and hooks are auto-discovered from their default directories.

## Install

**Locally**, once per machine — covers every project, nothing to add per project:

```bash
claude plugin marketplace add https://github.com/qmachard/claude-tools.git
claude plugin install dev-framework@claude-tools
```

**For remote (cloud) sessions**, once per project — cloud sessions never see
`~/.claude/`, so the project must declare the marketplace itself:

```bash
./scripts/install.sh /path/to/my-project
```

Full details, including why HTTPS matters and how a private repo still works in the
cloud: [docs/install.md](docs/install.md).

## Add a component

See [docs/authoring.md](docs/authoring.md).

## Versioning

`plugin.json` intentionally has **no `version` field**. Claude Code then resolves the
version from the git commit SHA, so every push to `main` is picked up on the next
`/plugin update`. Adding an explicit `version` would freeze consumers until it is
bumped by hand.

## Validate

```bash
./scripts/validate.sh
```

Runs `claude plugin validate` on each plugin and checks the marketplace JSON.
Also enforced in CI on every push and pull request.
