# Install in a host project

## Automated

From the `claude-tools` checkout:

```bash
./scripts/install.sh /path/to/my-project
```

The script adds the submodule at `.claude-tools/`, then merges the marketplace and
plugin entries into the host project's `.claude/settings.json`.

## Manual

### 1. Add the submodule

```bash
cd /path/to/my-project
git submodule add git@github.com:qmachard/claude-tools.git .claude-tools
```

### 2. Declare the marketplace in `.claude/settings.json`

```json
{
  "extraKnownMarketplaces": {
    "claude-tools": {
      "source": {
        "source": "directory",
        "path": "./.claude-tools"
      }
    }
  },
  "enabledPlugins": {
    "dev-framework@claude-tools": true
  }
}
```

Commit both files. On the next trusted launch, Claude Code prompts to install the
marketplace and enable the plugin.

### 3. Reload

```
/reload-plugins
```

## Cloning a project that uses it

```bash
git clone --recurse-submodules git@github.com:qmachard/my-project.git
```

On an existing checkout:

```bash
git submodule update --init --recursive
```

## Why `directory` and not `github`

A `directory` source points at the submodule already present in the checkout: no
network call, no separate authentication for this private repository. That matters
for remote Claude Code sessions, where the workspace is cloned but a second private
repo may not be reachable.

The trade-off: the framework version is pinned by the submodule commit. Updating is
explicit, which is the desired behaviour here.

To use the GitHub source instead — one less submodule, always on `main`, but requires
git credentials for the private repo in every environment:

```json
{
  "extraKnownMarketplaces": {
    "claude-tools": {
      "source": { "source": "github", "repo": "qmachard/claude-tools" },
      "autoUpdate": true
    }
  }
}
```

## Update the framework in a host project

```bash
cd /path/to/my-project
git submodule update --remote .claude-tools
git add .claude-tools && git commit -m "⬆️ Update claude-tools"
```

Then `/reload-plugins` in Claude Code.

## Shared rules

Claude Code has no native `rules` component. Files under
`plugins/dev-framework/rules/` are plain markdown, imported from the host project's
`CLAUDE.md`:

```markdown
@.claude-tools/plugins/dev-framework/rules/git-commit.md
```

This only works with the submodule install — the path must exist in the checkout.
