# Step 02 — Plan

Strategic planning. Create file-by-file implementation strategy.

## Rules
- NEVER start implementing — this is planning only
- Structure plan by FILE, not by feature
- Think hard before committing to a strategy — planning errors cost more than execution errors

## Process

1. **Think deeply** about the implementation strategy:
   - What files need to change and in what order
   - What are the dependencies between changes
   - What could go wrong

2. **Clarify ambiguities**: if anything is unclear, ask the user (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**

3. **Create implementation plan** — organized by file:
   ```
   ## Implementation Plan

   ### 1. path/to/file.ts (modify)
   - What changes and why
   - Dependencies: none / file X must be done first

   ### 2. path/to/new-file.ts (create)
   - What this file does
   - Dependencies: file 1
   ```

4. **Validate with `team-pm`** (Agent, subagent_type: `team-pm`, **`run_in_background: false`**) — unless economy mode:
   - Check acceptance criteria coverage
   - Verify each AC maps to at least one file change
   - Flag any gaps

5. **Create task list**:
   - `TaskCreate` for each planned file change (`subject`, `description`, `activeForm`) — it creates tasks as `pending` with no dependencies
   - Then wire the graph with `TaskUpdate` using `addBlockedBy` / `addBlocks` — dependencies CANNOT be set at creation time

6. **Present summary** and ask smart questions (not generic "ready to proceed?") — **MUST use `AskUserQuestion`**

## Completion Condition
When this step is complete, immediately load the routed next step from this step's process or Next section. Do not stop between this step and the selected next step.

## Next
- If `{tasks_mode}` or `{teams_mode}` → load `step-02b-tasks.md`
- Else → load `step-03-execute.md`
