# Step 00 — Initialize

## Rules
- Parse ALL flags before any other action
- Detect output target from project config
- Route to correct workflow based on mode

## Process

1. **Parse input**: Extract PRD path and flags from `$ARGUMENTS`
   - PRD path: first non-flag argument (file path)
   - Flags: `-a`, `-e`, `--edit`, `--stories`

2. **Detect output target**:
   - Read `.claude/project.json` at project root
   - If `github.owner` AND `github.repo` exist → `{output_target}` = "github", store `{github_config}`
   - Otherwise → `{output_target}` = "local"

3. **Set output paths**:
   - `{output_file}` = `docs/epics.md`
   - `{stories_folder}` = `docs/stories`
   - `{sprint_status_file}` = `docs/sprint-status.yaml`

4. **Route by mode**:
   - If `{edit_mode}` AND `{stories_only}` → load `step-03b-edit-stories.md`
   - If `{edit_mode}` → verify `{output_file}` exists, load `step-02b-edit-epics.md`
   - If no PRD path → ask user for path — **MUST use `AskUserQuestion`**
   - Else → load `step-01-validate.md`

5. **Show summary**:
   ```
   📋 Create Epics & Stories initialized
   PRD: {prd_path}
   Output: {output_target} ({output_file})
   Mode: {create|edit}
   Flags: [active flags]
   ```

## Completion Condition
When this step is complete, immediately load the routed next step from this step's process or Next section. Do not stop between this step and the selected next step.
