# Step 03b — Edit Stories

Modify existing stories without re-running the full workflow.

## Rules
- Read existing story before editing
- Preserve issue links and file references
- Update all dependent artifacts

## Process

1. **Load current state**:
   - Read `{output_file}` to get story list per epic
   - If `{output_target}` = "local": read story files from `{stories_folder}`
   - If `{output_target}` = "github": use `gh-issue` agent to read story issues

2. **Present stories**:
   ```
   📖 Stories:

   Epic 1: {title}
     1.1: {story title} — {status}
     1.2: {story title} — {status}
   Epic 2: {title}
     2.1: {story title} — {status}
   ...

   [N.M] Edit story — [+N] Add story to epic N — [-N.M] Remove story — [E] Edit epics — [Q] Done
   ```

3. **Edit loop** — for each user action:

   ### Edit Story
   - Show current story spec (title, AC, dev notes, deps)
   - Collaborate with user on changes
   - If `{output_target}` = "local": update story file
   - If `{output_target}` = "github": update story issue via `gh-issue` agent
   - Update summary row in `{output_file}`
   - Update `{sprint_status_file}` if title changed

   ### Add Story
   - Design new story with user (or use `team-pm` if not `{economy_mode}`)
   - If `{output_target}` = "local": create story file in `{stories_folder}`
   - If `{output_target}` = "github": create issue, link as sub-issue of epic
   - Add summary row to `{output_file}`
   - Add to `{sprint_status_file}`

   ### Remove Story
   - Confirm with user — **MUST use `AskUserQuestion`**
   - If `{output_target}` = "local": delete story file
   - If `{output_target}` = "github": close issue (state_reason: not_planned)
   - Mark as cancelled in `{output_file}` (strikethrough)
   - Update `{sprint_status_file}` (status: cancelled)

4. Repeat until user chooses [E] or [Q]

## Completion Condition
When this step is complete, immediately follow the decision tree below and load the selected next step. Do not stop between this step and the selected next step.

## Next Decision
- If user chose [E] → load `step-02b-edit-epics.md`
- If user chose [Q] → done
