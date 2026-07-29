# Step 02b — Edit Epics

Modify existing epics without re-running the full workflow.

## Rules
- Read existing state before making changes
- Preserve story links when renaming epics
- Update all dependent artifacts (sprint-status, FR coverage)

## Process

1. **Load current state**:
   - Read `{output_file}` (epics.md)
   - Read `{sprint_status_file}` if exists
   - If `{output_target}` = "github": use `gh-issue` agent to read epic issues

2. **Present current epics**:
   ```
   🏗️ Current Epics:

   Epic 1: {title} — {N} stories
   Epic 2: {title} — {N} stories
   ...

   [N] Edit epic N — [A] Add epic — [D] Delete epic — [S] Edit stories — [Q] Done
   ```

3. **Edit loop** — for each user edit:

   ### Edit Epic
   - Show current epic spec (title, goal, FRs, stories)
   - Collaborate with user on changes
   - Update `{output_file}`
   - If `{output_target}` = "github": update epic issue via `gh-issue` agent
   - Update FR coverage map if FRs changed
   - Update `{sprint_status_file}` if title changed

   ### Add Epic
   - Design new epic with user (or use `team-pm` if not `{economy_mode}`)
   - Add to `{output_file}`
   - If `{output_target}` = "github": create epic issue
   - Update FR coverage map

   ### Delete Epic
   - Confirm with user (stories will be orphaned or reassigned) — **MUST use `AskUserQuestion`**
   - Remove from `{output_file}`
   - If `{output_target}` = "github": close epic issue (state_reason: not_planned)
   - Update FR coverage map — flag uncovered FRs

4. Repeat until user chooses [S] or [Q]

## Completion Condition
When this step is complete, immediately follow the decision tree below and load the selected next step. Do not stop between this step and the selected next step.

## Next Decision
- If user chose [S] → load `step-03b-edit-stories.md`
- If user chose [Q] → done
