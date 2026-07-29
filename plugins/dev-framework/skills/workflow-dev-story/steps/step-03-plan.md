# Step 03 — Plan

Create implementation plan mapping story tasks to file changes.

## Rules
- NEVER start implementing
- Structure plan by TASK from the story, with file changes per task
- Validate AC coverage — every AC must map to at least one task

## Process

1. **Map tasks to file changes**: For each story task:
   ```
   ### Task N: [title]
   Files:
   - path/to/file.ts (modify/create) — [what changes]
   Dependencies: [task M / none]
   AC covered: [AC1, AC3]
   ```

2. **Validate with `team-pm`** (Agent, subagent_type: `team-pm`) — unless economy mode:
   - Check every AC is covered by at least one task
   - Flag gaps or ambiguities in the story
   - Suggest missing tasks if AC coverage is incomplete

3. **Create tasks**: TaskCreate one task per story task, in dependency order, with file list and plan details

4. **Identify parallel groups** (if `{teams_mode}`):
   - Which tasks can run in parallel (no dependencies)
   - Which must be sequential

5. **Present plan** and ask smart questions (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**

## Completion Condition
When this step is complete, immediately load and execute `step-04-implement.md`. Do not stop between this step and the next step.

## Next
Load `step-04-implement.md`
