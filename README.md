# claude-tools

Personal Claude Code development framework: agents, skills, rules and hooks shared
across projects. Two ways to get it:

- **Plugin `devflow`** — once per account, every session gets it, cloud included, with nothing
  committed in the projects. See [Cloud runner](#cloud-runner-plugin).
- **Installer** — copies the files into a project's `.claude/` or your `~/.claude/`.

## Cloud runner (plugin)

The repository is its own plugin marketplace (`.claude-plugin/marketplace.json`, marketplace
`qmachard`, plugin `devflow`): skills, agents and `hooks/hooks.json` are discovered at the root.

1. On claude.ai → **Customize → Plugins** (`claude.ai/customize/plugins`), add the marketplace
   `qmachard/claude-tools`, then enable `devflow`. On a Team/Enterprise plan, an owner can sync it
   instead from **Organization settings → Plugins & skills**.
2. Start a new cloud session: `/devflow:apex`, `/devflow:epic`… — or the bare `/apex` when no other
   skill uses that name.

A plugin cannot ship `.claude/rules/`, so `scripts/session-rules.sh` prints the rules at session
start (a `SessionStart` hook; stdout becomes context), skipping any rule the project or `~/.claude`
already holds as a file. `guard-push` is registered by the same `hooks/hooks.json`.

No version is pinned: the plugin follows the default branch, so a merge here reaches every new session.

**Moving a project to the plugin** — a project that still commits its own `.claude/skills` copies
loads both; drop the copies (the files listed in `.claude/.claude-tools.json`, and the manifest)
so the plugin is the only source.

### Without the plugin: environment setup script

When the plugin route isn't available, attach `claude-tools` to the session and install it
globally from the checkout — the setup script has no `gh` credentials, hence `--source`:

```bash
if [ -d claude-tools ]; then sh claude-tools/install.sh --source claude-tools --scope global --all; fi
```

The catch: it only works in sessions that have `claude-tools` attached.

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

The installer asks where to install, then shows tick-boxes for each category (agents,
skills, rules, hooks):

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
sh install.sh --skills all --hooks none              # every category defaults to all
sh install.sh --ref v1.2.0                           # install from a tag or branch
sh install.sh --source ../claude-tools --all         # from a local checkout, no gh needed
```

Any flag turns off the onboarding, which is what makes the script usable in CI. It also
falls back to a numbered prompt when the terminal can't do raw mode.

## Updating

Re-run the installer. Installing is additive: it replaces the components you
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
├── .claude-plugin/  # plugin.json + marketplace.json (plugin `devflow`)
├── agents/        # subagent definitions (*.md)   → .claude/agents/
├── skills/        # skills (<name>/SKILL.md)      → .claude/skills/
├── rules/         # always-on policies (*.md)     → .claude/rules/
├── hooks/         # hook scripts (*.sh)           → .claude/hooks/ + settings.json; hooks.json for the plugin
├── install.sh     # installer
├── lib/tui.sh     # the checkbox UI, sourced from the downloaded archive
└── scripts/       # validate.sh, session-rules.sh (plugin rules)
```

## Add a component

Drop the file in and commit — nothing to declare.

- **Agent**: `agents/<name>.md`, with `name` and `description` in the frontmatter.
- **Skill**: `skills/<name>/SKILL.md`, plus any supporting files alongside it. A skill
  that invokes others declares them with a `# claude-tools: requires=a,b` line in its
  frontmatter; the installer then pulls them in automatically.
- **Rule**: `rules/<name>.md`. Claude Code loads every file in `.claude/rules/` into each
  session, so put here what must hold everywhere — skills reference rules instead of
  copying them.
- **Hook**: `hooks/<name>.sh`, with a `# claude-tools: event=<Event> matcher=<Matcher>`
  line in its header. The installer registers it in `settings.json` from that line
  (merging with `python3`; without it, it prints the entry to add by hand). Add the same
  entry to `hooks/hooks.json` for the plugin, with `${CLAUDE_PLUGIN_ROOT}` in the path.

## Atomic skills

Workflows (`apex`, `fix`, `oneshot`, `epic`, `idea`) orchestrate; atomic skills do one job and are
invoked by the workflows — or directly, when their description matches the request.
Code review is not one of them: `apex -x` and `fix -r` call Claude Code's built-in
`/code-review` (plus `/security-review` when the diff touches auth, input or secrets).

| Skill | Job |
| :--- | :--- |
| `reproduce-bug` | Reproduce a bug and pin its root cause (log technique when it won't reproduce) |
| `plan-change` | Context, file-by-file plan, PR split check, task graph |
| `verify` | Static checks, then the project's build/typecheck/lint/tests — never a real-conditions run |
| `reconcile-docs` | Patch PRD / architecture / UX docs to match what was built, after approval |
| `ship` | Explicit-path commit, guarded push, plain-French PR (`references/pr-description.md`) |
| `review-feedback` | Apply the review comments of a PR |
| `issue-brief` | Turn a GitHub issue (or one step of an epic plan) into the task brief, base branch and PR link line |

## GitHub issues: idea → epic → apex

```
/idea <idée>                      → issue labeled `idea`, framed (insight, risk, plan, impact)
/epic <issue>                     → plan in the issue body, branch epic-<issue>-<slug>, one prompt per step
/apex -p --issue <n> --step <N> --base epic-<n>-<slug>   → one PR per step, into the epic branch
/apex -p --issue <n>              → a plain issue: branch feat/<n>-<slug>, PR with `Closes #<n>`
/fix -pr --issue <n>              → same for a bug
```

`/epic --session <issue>` launches the next wave of steps as cloud sessions, one `/apex` each. The
plan lives in the issue, never in the repo. All GitHub calls go through `gh api` REST
(`rules/github.md`): porcelain and GraphQL are refused in cloud sessions.

### What the skills read from a project

They carry no project constant; each one is read from the project's `CLAUDE.md` and the docs it
indexes, and skipped when absent: PRD index and phases, object-model doc and its admission rule,
UX and architecture docs, seed/reset command, formatter and doc checks, brand spelling, and the
GitHub Project that tracks epics (fields Levier · Phase · Effort).

### Writing a skill or rule

Claude Code's system prompt and its tool descriptions already cover generic hygiene: read before editing, stay in scope, no unrequested comments or docs, honest reporting, background agents, task and workflow mechanics, git safety. A skill carries only what they don't — the domain procedure, its gates, its output block. Restating the defaults costs context on every load and dilutes what is actually specific.

## Rules and hooks

| Component | What it does |
| :--- | :--- |
| `rules/language.md` | Chat in French; code, commits and files in English; PRs in plain French |
| `rules/concision.md` | Shortest output that does the job; no redundant sentence in the UI you build |
| `rules/testing.md` | Never test in real conditions — automated checks only, the user tests |
| `rules/interactive-stops.md` | Every confirmation goes through `AskUserQuestion`, even in bypass mode |
| `rules/github.md` | GitHub through `gh api` REST; owner/repo from the remote; `Closes #<n>` |
| `hooks/guard-push.sh` | Blocks `git push` to `main`/`master` (explicit ref, `--all`, or a bare push from that branch) |

A rule is a request the model follows; a hook is enforced. Anything that must never
happen belongs in a hook.

Keep a skill's frontmatter `name` equal to its folder name: Claude Code resolves skills
by folder (and a plugin namespaces them by folder), so a diverging `name` is a trap. `scripts/validate.sh` warns about it, and
checks agent frontmatter, skill dependencies, rules, hook headers, plugin manifests, installer syntax, and runs the
`guard-push` test cases:

```bash
./scripts/validate.sh
```

Runs in CI on every push and pull request.
