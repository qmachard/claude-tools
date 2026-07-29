# Step 00 — Initialize

## Rules
- Parse ALL flags before any other action
- PRD is REQUIRED — abort if not found
- Detect existing workflow for continuation

## Process

1. **Parse input**: Extract PRD path and flags from `$ARGUMENTS`

2. **Check for continuation**:
   - If `{continue_mode}` OR `docs/architecture.md` exists with `stepsCompleted` frontmatter → load `step-00b-continue.md`

3. **Discover input documents**:
   - **PRD**: Use provided path, or search `docs/prd.md`, `docs/prd/*.md`
   - **UX Design**: Search `docs/ux.md`, `docs/ux-design.md`, `docs/ux/*.md`
   - **Research**: Search `docs/research*.md`
   - **Epics**: Search `docs/epics.md`
   - For sharded docs (folder with index.md), load all files
   - If no PRD found → report error, ask user — **MUST use `AskUserQuestion`**

4. **Read all discovered documents fully**

5. **Create initial output file**:
   - Create `docs/` directory if needed
   - Initialize `docs/architecture.md` with frontmatter:
     ```yaml
     ---
     stepsCompleted: []
     inputDocuments: []
     ---
     # {project_name} — Architecture Decision Document
     ```
   - Update `inputDocuments` with discovered file paths

6. **Present to user** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🏗️ Architecture Workflow initialized

   Documents found:
   - PRD: {path} ✓
   - UX Design: {path} ✓ / not found
   - Research: {path} ✓ / not found
   - Epics: {path} ✓ / not found

   [C] Continue to context analysis
   ```

7. Wait for user confirmation (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**

## Completion Condition
When this step is complete, immediately load the routed next step from this step's process or Next section. Do not stop between this step and the selected next step.

## Next
Load `step-01-context.md`
