# claude-tools

Personal Claude Code development framework: agents and skills shared across projects,
installed by script into `.claude/`.

## Prerequisite

The [GitHub CLI](https://cli.github.com) (`gh`), authenticated:

```bash
brew install gh && gh auth login
```

This repository is private, so a plain `curl` gets a 404 — `gh` carries the
authentication. It is the only requirement; the installer is POSIX `sh` and uses nothing
else.

## Install

From the root of a project:

```bash
gh api repos/qmachard/claude-tools/contents/install.sh -H "Accept: application/vnd.github.raw" | sh
```

The installer asks where to install, then shows tick-boxes for the agents and skills:

```
  Agents
  ↑↓ move · space toggle · a all · n none · enter confirm
  ❯ [x] team-architect
    [x] team-dev
    [ ] team-seo
```

Everything is preselected — untick what you don't want.

### Scopes

| Scope | Location | Use it for |
| :--- | :--- | :--- |
| `project` | `./.claude` | Commit it, and remote (cloud) sessions get it too |
| `global` | `~/.claude` | This machine only |

Cloud sessions only ever see a clone of the project, never your `~/.claude`, so anything
that must work remotely belongs in the project scope **and has to be committed**.

Commit `.claude/.claude-tools.json` along with the rest. It records the ref that was
installed and the exact files the installer wrote, which is what lets a later run — from
another clone or another machine — clean up before reinstalling instead of treating those
files as yours and refusing to touch them.

### Without the questions

```bash
sh install.sh --all                                  # everything, project scope
sh install.sh --scope global --agents team-pm,team-ux --skills none
sh install.sh --agents 1,3-5 --skills all            # indices and ranges work too
sh install.sh --ref v1.2.0                           # install from a tag or branch
```

Any flag turns off the onboarding, which is what makes the script usable in CI. It also
falls back to a numbered prompt when the terminal can't do raw mode.

## Updating

Re-run the installer. Installing is additive: it replaces the agents and skills you
pick and leaves everything else in place, so a run that only refreshes one skill never
removes the ones you installed earlier. The manifest at `.claude/.claude-tools.json`
keeps tracking them all.

Pass `--prune` when you do want a clean sync — anything a previous run installed and
this one didn't select gets removed.

Files you put in `.claude/` yourself are never touched: if a name collides with
something the manifest doesn't track — a symlink to another checkout, say — the
installer stops and asks before overwriting, and refuses outright in non-interactive
mode unless you pass `--force`.

## Layout

```
claude-tools/
├── agents/        # subagent definitions (*.md)   → .claude/agents/
├── skills/        # skills (<name>/SKILL.md)      → .claude/skills/
├── install.sh     # installer
├── lib/tui.sh     # the checkbox UI, sourced from the downloaded archive
└── scripts/validate.sh
```

## Add a component

Drop the file in and commit — nothing to declare.

- **Agent**: `agents/<name>.md`, with `name` and `description` in the frontmatter.
- **Skill**: `skills/<name>/SKILL.md`, plus any supporting files alongside it.

Keep a skill's frontmatter `name` equal to its folder name: Claude Code resolves skills
by folder, so a diverging `name` is a trap. `scripts/validate.sh` warns about it, and
checks agent frontmatter and installer syntax:

```bash
./scripts/validate.sh
```

Runs in CI on every push and pull request.
