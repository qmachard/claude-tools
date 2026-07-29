# claude-tools

Personal Claude Code development framework: agents and skills shared across projects.

Released as versioned GitHub releases and installed into a project's `.claude/`
directory by a bash script. The installed files are committed to the host project — that
is what makes them available in remote (cloud) Claude Code sessions, which only ever see
a clone of the repository.

## Layout

```
claude-tools/
├── agents/        # subagent definitions (*.md)      → .claude/agents/
├── skills/        # skills (<name>/SKILL.md)         → .claude/skills/
├── commands/      # flat slash-commands (*.md)       → .claude/commands/
├── rules/         # rule markdown                    → .claude/rules/
├── install.sh     # installer
└── scripts/
    └── validate.sh
```

These four directories map onto the project-level locations Claude Code loads directly
from a repository clone. Hooks and workflows aren't installed: hooks belong in the host
project's `settings.json` rather than a directory, and there is no project-level
`workflows/` location.

## Install into a project

From the project root:

```bash
gh api repos/qmachard/claude-tools/contents/install.sh -H "Accept: application/vnd.github.raw" | bash
```

This repository is private, so the fetch goes through `gh` rather than a plain `curl`.

Pin a version by passing a tag, otherwise the latest release is used:

```bash
./install.sh v0.1.0
```

Then commit — the point of the whole thing:

```bash
git add .claude && git commit -m "⬆️ Install claude-tools"
```

### Updating

Re-run the installer. It reads `.claude/.claude-tools.json`, removes exactly what the
previous run wrote, and installs the new version. Files you added to `.claude/` yourself
are left alone.

## Release

```bash
git tag v0.1.0 && git push origin v0.1.0
```

The tag triggers CI, which validates the contents and publishes the release. The
installer downloads the release's source archive, so no assets need uploading.

## Add a component

Drop the file in the matching directory and commit — nothing to declare.

- **Agent**: `agents/<name>.md`, with `name` and `description` in the frontmatter.
- **Skill**: `skills/<name>/SKILL.md`, plus any supporting files alongside it.

Keep a skill's frontmatter `name` equal to its folder name. Claude Code resolves skills
by folder, so a diverging `name` is a trap; `scripts/validate.sh` warns about it.

```bash
./scripts/validate.sh
```

Checks agent frontmatter, skill structure and installer syntax. Runs in CI on every push
and before every release.
