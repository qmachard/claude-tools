# Install

Two independent setups. Local sessions read your user settings; cloud sessions only
read the repository. Do both if you work in both places.

## Local — once per machine, covers every project

```bash
claude plugin marketplace add https://github.com/qmachard/claude-tools.git
claude plugin install dev-framework@claude-tools
```

This writes to `~/.claude/settings.json`, so the plugin is active in every project on
this machine. Nothing to add to individual projects.

Refresh after a push to `main`:

```bash
claude plugin update dev-framework@claude-tools
```

### Prerequisite: HTTPS git credentials

The repository is private, and the marketplace is cloned over HTTPS. Wire your `gh`
token into git once:

```bash
gh auth setup-git
```

Without it, the clone fails with `Repository not found` — which is what GitHub returns
for a private repo when authentication didn't succeed.

## Remote (cloud sessions) — once per project

Plugins enabled only in your user settings are **not** available in cloud sessions: the
session VM is a fresh clone of the project, and never sees `~/.claude/`. The project
has to declare the marketplace itself.

```bash
/path/to/claude-tools/scripts/install.sh /path/to/my-project
```

Or write `.claude/settings.json` by hand and commit it:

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

Claude Code installs the plugin at session start, before Claude begins working.

### Why a private repo works

A cloud session can reach any repository the connected GitHub account can see, not only
the one attached to the session. Git credentials are swapped in by the GitHub proxy, and
cloning and fetching work normally — only the GitHub *API* and release-asset requests are
restricted to attached repositories. So `claude-tools` stays private.

### Why `git` + HTTPS and not the `github` shorthand

A `github` `owner/repo` source clones over **SSH** by default, and a cloud VM has no SSH
key of yours. An explicit HTTPS URL authenticates through the GitHub proxy in the cloud,
and through the `gh` credential helper locally — one config that works in both places.

The alternative is to keep the shorthand and set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` in
the cloud environment's variables at [claude.ai/code](https://claude.ai/code). That means
configuring the environment separately, so the explicit URL is preferred here.

## Shared rules

Claude Code has no native `rules` plugin component, and a plugin is installed into a
cache directory rather than checked out into the project — so there is no stable path a
project's `CLAUDE.md` can `@`-import.

Two options that do work:

- **Ship the rule as a skill** (`skills/<name>/SKILL.md`). This is the plugin-native
  route: it travels with the plugin and works identically locally and in the cloud.
- **Keep it in the host project** under `.claude/rules/`, which cloud sessions load
  straight from the clone. Right for anything project-specific anyway.

The `rules/` directory in the plugin is kept as a staging area for rule text that hasn't
been turned into a skill yet.
