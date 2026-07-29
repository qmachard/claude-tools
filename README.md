# claude-tools

Personal Claude Code development framework, distributed as a **plugin marketplace**
and consumed by projects as a **git submodule**.

The goal: one versioned source of truth for the agents, skills, workflows and hooks
used across every project — locally and in remote Claude Code sessions.

## Layout

```
claude-tools/
├── .claude-plugin/
│   └── marketplace.json          # marketplace catalog (repo root = marketplace)
├── plugins/
│   └── dev-framework/            # the plugin itself
│       ├── .claude-plugin/
│       │   └── plugin.json       # plugin manifest
│       ├── agents/               # subagent definitions (*.md)
│       ├── commands/             # flat slash-commands (*.md)
│       ├── skills/               # skills (<name>/SKILL.md)
│       ├── workflows/            # workflow scripts (*.js)
│       ├── hooks/hooks.json      # event hooks
│       └── rules/                # shared rules, imported from a host CLAUDE.md
├── docs/
│   ├── install.md                # add the framework to a project
│   └── authoring.md              # how to add a component
└── scripts/
    ├── install.sh                # add submodule + wire host settings
    └── validate.sh               # local validation
```

Components are auto-discovered from their default directories — `plugin.json` only
carries metadata, so adding a skill or an agent means dropping a file in and committing.

## Install in a project

```bash
./scripts/install.sh /path/to/my-project
```

Or manually — see [docs/install.md](docs/install.md).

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
