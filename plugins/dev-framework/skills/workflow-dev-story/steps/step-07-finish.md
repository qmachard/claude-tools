# Step 07 — Finish

Commit, push, create PR, update story status.

## Rules
- NEVER auto-commit and NEVER push without user confirmation (unless `{auto_mode}` or `{pr_mode}`) — **MUST use `AskUserQuestion`**, and group commit + push into ONE prompt (do not ask twice)
- When `{pr_mode}`: the `-p`/`--pr` flag pre-authorizes commit + push + PR. Commit, push, and open the PR directly — no confirmation. The branch is already guaranteed non-`main`/`master` and targets `{base_branch}` (resolved at init step-00), so no extra check is needed.
- NEVER create PR with uncommitted changes
- Always reference story source in commit/PR
- PRs MUST target `{base_branch}` (the branch resolved at init — typically the epic branch when running inside an epic worktree). NEVER target `main` unless `{base_branch}` is `main`.
- If `{worktree_mode}`: commit/push/PR run from inside `{worktree_path}`. NEVER auto-remove the worktree at finish — leave it in place so the user can inspect it; mention the cleanup command in the summary (`git worktree remove {worktree_path}`).

## Reconcile Project Docs (run BEFORE the final commit — `team-pm` · `team-architect` · `team-ux`)

Implementation always drifts from the spec. Before shipping, propagate the **decisions taken during this story** back into the project docs while the context is fresh, so PRD / architecture / UX stay honest.

1. **Collect implementation decisions** — from this run's context (plan from step-03, review findings from step-06, task notes) and the actual diff (`git diff {base_branch}...HEAD`, or the working tree when no branch). Keep only what deviates from or extends the original story/AC:
   - **Architecture** — libraries swapped, new patterns, structural moves, new endpoints/data models, boundaries that shifted, caching/perf/security decisions not planned.
   - **UX** (UI stories only) — flows, screens, components, states or interactions that changed vs the spec.
   - **Product / scope** — features dropped, deferred, added, or reshaped; acceptance criteria that changed; new requirements that surfaced.
   - If there are **no material decisions** → note `Docs: no reconciliation needed` in the summary and skip to `## Process`.

2. **Locate target docs** (skip a dimension when its doc is absent — never create a doc that doesn't exist):
   - Architecture → `docs/architecture.md`
   - UX → `docs/ux.md`, `docs/ux-design.md`, or `docs/ux/*.md`
   - PRD → `docs/prd.md` or `docs/prd/*.md`

3. **Draft updates in parallel** — for each dimension that has BOTH a doc AND relevant decisions, spawn the owning agent (they edit distinct files, so no conflict; never `git stash` / `git add .` — see [[feedback-git-parallel-agents]]):
   - `team-architect` → architecture doc
   - `team-ux` → UX doc (UI stories only)
   - `team-pm` → PRD
   - Each agent receives its decision list + the target file, and must produce a **surgical, minimal patch**: update only what changed, preserve the doc's voice / structure / frontmatter, record deferrals and drops explicitly instead of deleting silently. No rewrites.
   - Economy mode (`{economy_mode}`): make the edits directly with `Edit`, no subagents.

4. **Confirm before persisting** (garde-fou — NEVER silent doc changes): present a consolidated summary of proposed doc changes (per file: which sections change and why). **MUST use `AskUserQuestion` regardless of `{auto_mode}` / `{pr_mode}`** — options: "Apply all" / "Apply selected" / "Skip doc updates".

5. **Apply & stage** — on approval, write the approved edits and add the updated doc files to the explicit staged file list in step 1 of `## Process` below (so they land in the story's final commit). If skipped, note it in the final summary.

## Process

1. **Final commit + push** (if `{branch_mode}`) — **ONE grouped prompt**:
   - Check for uncommitted changes and compute the list of commits ahead of `{base_branch}` to push.
   - Build the proposed commit message:
     - Local: `✅ Complete story: {story title}`
     - GitHub: `✅ Complete story #{issue_number}: {story title}`
   - Display:
     ```
     Uncommitted diff: <summary>
     Proposed commit: <message>
     Commits to push: <N> commits → origin/{branch_name}
     ```
   - Single `AskUserQuestion` (unless `{auto_mode}` or `{pr_mode}`): proceed with commit + push? Options: "Yes, commit & push" / "Edit commit message" / "Abort". When `{pr_mode}`: skip the prompt and proceed directly with commit + push.
   - On Yes: stage explicit changed files (NEVER `git add .` / `git add -A` — see [[feedback-git-parallel-agents]]), `git commit -m "..."`, then `git push -u origin {branch_name}`.
   - If no uncommitted changes and nothing to push: skip silently.
   - If no uncommitted changes but local commits ahead: just push (still one prompt to confirm push unless `{auto_mode}` or `{pr_mode}`).

2. **Create PR** (if `{pr_mode}`):
   - Ensure `{base_branch}` exists on the remote (`git ls-remote --exit-code --heads origin {base_branch}`). If missing on the remote, push it directly (`git push -u origin {base_branch}`) — do NOT ask, this is the obvious next step.
   - Command: `gh pr create --base {base_branch} --head {branch_name} --title "..." --body "..."`
   - Title: `✨ {story title}`
   - Body includes:
     - Story reference (file path or `Closes #{issue_number}`)
     - Target branch note: `Base: {base_branch}` (especially useful when not `main`, e.g. epic branches)
     - Summary of changes
     - AC verification table
     - Files modified
   - If GitHub source: body includes `Closes #{issue_number}` to auto-close

3. **Update story status**:

   ### Local File
   - Update status line to `status: done` (or `status: review` if `{pr_mode}`)

   ### GitHub Issue
   - **Update labels** via `gh-issue` agent:
     - Remove `in-progress` label
     - Add `done` label (or `in-review` if `{pr_mode}`)
     - Prompt: "On {owner}/{repo} issue #{story_path}: remove label 'in-progress', add label '{done|in-review}'. Create the label if it doesn't exist."
   - **Comment on issue** via `gh-issue` agent — this is the ONLY comment posted during the entire workflow:
     ```
     🤖 Story complete

     **Tasks ({N}/{N}):**
     - [x] Task 1 — brief description
     - [x] Task 2 — brief description

     **Files changed ({N}):**
     - `path/to/file.ts` — what changed
     - `path/to/other.ts` — what changed

     **Quality:**
     ✅ Typecheck · ✅ Lint · ✅ Tests

     **AC verification:**
     | AC | Status | Evidence |
     |----|--------|----------|
     | AC1: description | ✅ | how verified |
     | AC2: description | ✅ | how verified |

     {if review}
     **Code review:** {N} findings — {N} resolved
     | # | Severity | File | Finding | Resolution |
     |---|----------|------|---------|------------|
     | 1 | HIGH | path:L42 | Description | Fixed / Dismissed |
     {/if}

     📎 PR: {pr_url}
     ```
   - If `{pr_mode}` and PR created: the `Closes #N` in PR body handles closing

4. **Summary**:
   ```
   🏁 Story Complete: {story title}

   ✓ Loaded     ✓ Analyzed    ✓ Planned
   ✓ Implemented ✓ Validated  [✓ Reviewed]

   Source:   {story_source} — {story_path}
   Base:     {base_branch}
   Branch:   {branch_name}
   Worktree: {worktree_path}   (only if worktree_mode — remove with `git worktree remove {worktree_path}`)
   PR: {pr_url} (→ {base_branch})
   Commits: N
   Files changed: N
   AC: N/N verified
   ```

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
