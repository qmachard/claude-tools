# claude-tools

Personal Claude Code development framework, distributed as a **plugin marketplace**.

One versioned source of truth for the agents, skills, workflows and hooks used across
every project — locally and in remote (cloud) Claude Code sessions.

## Layout

```
claude-tools/
├── .claude-plugin/
│   └── marketplace.json          # marketplace catalog (repo root = marketplace)
├── plugins/
│   └── dev-framework/            # the plugin itself
│       ├── .claude-plugin/
│       │   └── plugin.json       # plugin manifest
│       ├── agents/               # 14 subagent definitions (*.md)
│       ├── commands/             # flat slash-commands (*.md)
│       ├── skills/               # 20 skills (<name>/SKILL.md)
│       ├── workflows/            # workflow scripts (*.js)
│       ├── hooks/hooks.json      # event hooks
│       └── rules/                # staging area for rule text (see docs/install.md)
├── docs/
│   ├── install.md                # local and remote setup
│   ├── authoring.md              # how to add a component
│   └── templates/                # starting points for a new agent/skill/workflow
└── scripts/
    ├── install.sh                # declare the marketplace in a host project
    └── validate.sh               # local validation
```

Components are auto-discovered from their default directories — `plugin.json` only
carries metadata, so adding a skill or an agent means dropping a file in and committing.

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

See [docs/authoring.md](docs/authoring.md), and the starting points in
[docs/templates/](docs/templates).

## Cross-component references

Skills and agents call each other by **bare name** — `subagent_type: "team-dev-front"`,
`/explore`, `Skill tool: code-review` — not by the namespaced `dev-framework:` form.
This is deliberate: the bare names stay valid as long as nothing else defines the same
name, and they don't couple the content to the plugin's name.

The consequence: don't reintroduce a user-scope agent or skill under a name this plugin
already uses. That's why the `~/.claude/agents` and `~/.claude/skills` symlinks were
removed when this content moved here.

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
