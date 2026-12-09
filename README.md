# claude-tools

Personal Claude Code development framework: agents, skills, rules and hooks shared
across projects, distributed as the plugin **`devflow`** — enabled once per account, every
session gets it, cloud included, with nothing committed in the projects.

## Install

The repository is its own plugin marketplace (`.claude-plugin/marketplace.json`, marketplace
`qmachard`, plugin `devflow`): skills, agents and `hooks/hooks.json` are discovered at the root.

1. On claude.ai → **Customize → Plugins** (`claude.ai/customize/plugins`), add the marketplace
   `qmachard/claude-tools`, then enable `devflow`.
2. Start a new session: `/devflow:dev`, `/devflow:epic`… — or the bare `/dev` when no other
   skill uses that name.

No version is pinned: the plugin follows the default branch, so a merge here reaches every new session.

A plugin cannot ship `.claude/rules/`, so `scripts/session-rules.sh` prints the rules at session
start (a `SessionStart` hook; stdout becomes context), skipping any rule the project or `~/.claude`
already holds as a file. `guard-push` is registered by the same `hooks/hooks.json`.

**Projects installed by the former script** — their `.claude/` copies load alongside the plugin
(and still expose `/apex`): delete the files listed in `.claude/.claude-tools.json`, the manifest
itself, and the `guard-push` entry of `.claude/settings.json`.

## Layout

```
claude-tools/
├── .claude-plugin/  # plugin.json + marketplace.json (plugin `devflow`)
├── agents/          # subagent definitions (*.md)
├── skills/          # skills (<name>/SKILL.md)
├── rules/           # always-on policies (*.md), printed at session start
├── hooks/           # hooks.json + hook scripts (*.sh)
└── scripts/         # validate.sh, session-rules.sh
```

## Add a component

Drop the file in and commit; only a hook needs declaring.

- **Agent**: `agents/<name>.md`, with `name` and `description` in the frontmatter.
- **Skill**: `skills/<name>/SKILL.md`, plus any supporting files alongside it.
- **Rule**: `rules/<name>.md`. Printed into every session at start, so put here what must
  hold everywhere — skills reference rules instead of copying them.
- **Hook**: `hooks/<name>.sh`, registered in `hooks/hooks.json` with
  `${CLAUDE_PLUGIN_ROOT}/hooks/<name>.sh` in the command.

## Atomic skills

Workflows (`dev`, `fix`, `oneshot`, `epic`, `idea`) orchestrate; atomic skills do one job and are
invoked by the workflows — or directly, when their description matches the request.
Code review is not one of them: `dev -x` and `fix -r` call Claude Code's built-in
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

## GitHub issues: idea → epic → dev

```
/idea <idée>                      → issue labeled `idea`, framed (insight, risk, plan, impact)
/epic <issue>                     → plan in the issue body, branch epic-<issue>-<slug>, one prompt per step
/dev -p --issue <n> --step <N> --base epic-<n>-<slug>   → one PR per step, into the epic branch
/dev -p --issue <n>              → a plain issue: branch feat/<n>-<slug>, PR with `Closes #<n>`
/fix -pr --issue <n>              → same for a bug
```

`/epic --session <issue>` launches the next wave of steps as cloud sessions, one `/dev` each. The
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
checks agent frontmatter, rules, hook scripts and their registration, plugin manifests, and runs the
`guard-push` test cases:

```bash
./scripts/validate.sh
```

Runs in CI on every push and pull request.
