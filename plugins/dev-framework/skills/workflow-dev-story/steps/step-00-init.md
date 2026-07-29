# Step 00 — Initialize

## Rules
- Parse ALL flags before any other action
- `examine_mode` defaults to `true` — use `--no-examine` to disable
- `pr_mode` implies `branch_mode`
- `worktree_mode` (`-w`) runs the whole workflow inside a dedicated git worktree. It does NOT imply `branch_mode`: with `-b`/`-p` the worktree carries the new story branch; without them it is a detached checkout of `{base_branch}`.
- `teams_mode` implies tasks tracked via TaskCreate
- Detect story source: file path → "file", dotted number (N.M) → "story-number", integer → "github"
- `{base_branch}` defaults to the branch checked out when the workflow starts (supports epic worktrees). Override via `--base <branch>`.
- If the current branch is itself a `feat/story-*` branch, resolve `{base_branch}` to its parent automatically (via git config `branch.<name>.parent`, then `@{upstream}`, then `main`/`master`) — do NOT use a sibling story as the base, and do NOT ask the user. This handles the common case of running dev-story repeatedly in the same epic worktree.

## Process

1. **Parse input**: Extract story reference and all flags from `$ARGUMENTS`. Capture the value of `--base <branch>` if present (sets `{base_branch}` explicitly).
2. **Detect source**:
   - Argument is a file path (contains `/` or `.md`) → `{story_source}` = "file"
   - Argument is a dotted number like `1.2`, `2.1`, `3.4` → `{story_source}` = "story-number"
   - Argument is an integer → `{story_source}` = "github"
   - No argument → ask user — **MUST use `AskUserQuestion`**

3. **Resolve story number** (if `{story_source}` = "story-number"):
   - Read `.claude/project.json` at project root
   - **If `github` config exists** → resolve via GitHub using `gh-issue` agent:
     - Spawn `gh-issue` agent (Agent, subagent_type: `gh-issue`) with prompt: "Search for a story numbered {story_number} in {owner}/{repo}. List issues whose title contains 'Story {story_number}', '[{story_number}]', or 'story-{story_number}'. Return the issue number and title of matches."
     - If found → set `{story_source}` = "github", `{story_path}` = matched issue number
     - If not found → report error with search results
   - **If no `github` config** → resolve via local files:
     - Search for `docs/stories/story-{N.M}-*.md` using Glob
     - If exactly one match → set `{story_source}` = "file", `{story_path}` = matched file path
     - If multiple matches → show them, ask user to pick — **MUST use `AskUserQuestion`**
     - If none → abort with a clear error suggesting `/create-story {N.M}`. Do NOT prompt — the user will start a new workflow if they want to create the story.

4. **Load project config** (if `{story_source}` = "github"):
   - Read `.claude/project.json` at project root
   - Extract `{github_config}` (owner, repo)
   - If missing → report error, ask user to create it

5. **Resolve base branch** (always, regardless of `{branch_mode}`):
   - Compute `{branch_name}` = `feat/story-{identifier}` where `{identifier}` is the dotted story number, the GitHub issue number, or the slug derived from the local filename. (Needed here to detect re-runs and sibling stories.)
   - If `--base <branch>` was provided: set `{base_branch}` to that value. If it does not exist locally, run `git fetch origin {base_branch}` and retry. If still missing, abort with a clear error (do NOT ask).
   - Else: read `current_branch` = `git branch --show-current`.
     - If `current_branch` == `{branch_name}` (re-run on the same story): set `{base_branch}` = `git config --get branch.{branch_name}.parent` (the value we persist below), fallback to `git rev-parse --abbrev-ref {branch_name}@{upstream}`, fallback to `main`/`master`.
     - Else if `current_branch` matches `feat/story-*` (we are on a sibling story branch, typically because the previous dev-story run left us there): set `{base_branch}` = `git config --get branch.{current_branch}.parent`, fallback to `git rev-parse --abbrev-ref {current_branch}@{upstream}`, fallback to `main`/`master`. Never use a sibling story branch as the base.
     - Else if `current_branch` is empty (detached HEAD — no branch checked out): set `{base_branch}` = `main`/`master`.
     - Else: set `{base_branch}` = `current_branch` (typical epic-worktree case, or `main`/`master`).

6. **Worktree setup** (if `{worktree_mode}`) — takes precedence over in-place branch setup below:
   - Compute `{worktree_path}` = `../{repo_dir_name}-worktrees/{identifier}`, a sibling of the repo root (`{repo_dir_name}` = basename of the repo root, `{identifier}` = the story identifier). Keep it outside the repo tree so it is never scanned or committed.
   - If `{worktree_path}` already exists and is a registered worktree (re-run): reuse it — skip creation.
   - Ensure the base ref exists locally: if `git rev-parse --verify {base_branch}` fails, run `git fetch origin {base_branch}` first. If still missing, abort with a clear error (do NOT ask).
   - Create the worktree from `{base_branch}` (resolved in step 5 — the current branch, or `main`/`master` when HEAD is detached):
     - If `{branch_mode}`: `git worktree add -b {branch_name} {worktree_path} {base_branch}` — the new story branch lives in the worktree. Then persist the parent: `git -C {worktree_path} config branch.{branch_name}.parent {base_branch}`.
     - Else: `git worktree add --detach {worktree_path} {base_branch}` — detached checkout at `{base_branch}` (a branch already checked out in the main tree cannot be checked out again in a second worktree, hence `--detach`).
   - Do NOT stash or move uncommitted changes from the main tree (see [[feedback-git-parallel-agents]]); the worktree starts from a clean checkout of `{base_branch}`.
   - **Operate inside `{worktree_path}` for the entire remainder of the workflow** — analyze, implement, validate, commit, and PR all run there. Change into it now (`cd {worktree_path}`) and run every subsequent git/file command with the worktree as the working directory.
   - Store `{worktree_path}`, `{branch_name}` (if `{branch_mode}`), and `{base_branch}`.
   - Report in one line (e.g. `Created worktree at ../repo-worktrees/8.2 from epic/8 (branch feat/story-8.2).` or `... (detached at epic/8).`).

7. **Branch setup** (if `{branch_mode}` and NOT `{worktree_mode}` — worktree mode already created the branch above):
   - If `current_branch` == `{branch_name}`: re-run — keep the branch as-is. Skip creation.
   - Else: switch to `{base_branch}` if needed, then create `{branch_name}` from it (`git switch -c {branch_name} {base_branch}`). Act directly — do NOT ask for confirmation: the user asked for `-b`/`--pr` and the parent was resolved deterministically in step 5.
     - If the working tree has uncommitted changes blocking the switch: abort with a clear error listing the dirty files. Do NOT stash, do NOT auto-commit (see [[feedback-git-parallel-agents]]).
   - Persist the parent for future re-runs: `git config branch.{branch_name}.parent {base_branch}`.
   - Store `{branch_name}` and `{base_branch}`.
   - Report what was done in one line (e.g. `Created feat/story-8.2 from epic/8 (was on feat/story-8.1).`).

8. **Show summary** (include resolved source if story-number was used):
   ```
   📖 Dev Story initialized
   Source:   {story_source} — {story_path}
   Base:     {base_branch}
   Branch:   {branch_name}
   Worktree: {worktree_path}   (only if worktree_mode)
   Flags: [active flags]
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-01-load-story.md`. Do not stop between this step and the next step.

## Next
Load `step-01-load-story.md`
