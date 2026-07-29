# Step 00b — Continue Existing Workflow

Resume an interrupted architecture workflow.

## Process

1. **Read existing `docs/architecture.md`** completely (content + frontmatter)

2. **Analyze state**:
   - `stepsCompleted`: which steps are done
   - `inputDocuments`: what was loaded
   - Scan document sections to detect progress

3. **Present to user** — **MUST use `AskUserQuestion`**:
   ```
   🔄 Architecture workflow found for {project_name}

   Steps completed: {list}
   Sections present: {list of H2 sections}
   Input documents: {count} files

   [R] Resume from where we left off (step {N})
   [O] Overview all remaining steps
   [X] Start over (will overwrite)
   ```

4. **Handle choice** — **MUST use `AskUserQuestion`**:
   - **R**: Load the next incomplete step file
   - **O**: List remaining steps with brief descriptions, let user pick
   - **X**: Confirm, then delete and restart from `step-00-init.md`

## Completion Condition
When this step is complete, immediately load and execute the step selected by the user. If the user chooses restart, return to `step-00-init.md`. Do not stop between this step and the selected next step.
