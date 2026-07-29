# Step 00 — Initialize

## Rules
- Parse ALL flags before any other action
- Detect mode: create / continue

## Process

1. **Parse input**: Extract document path and flags from `$ARGUMENTS`

2. **Route by mode**:
   - If `{continue_mode}` OR `docs/prd.md` exists with `stepsCompleted` → load `step-00b-continue.md`
   - Else → create mode

3. **Discover input documents** (create mode):
   - **Product Brief**: Argument path, `docs/brief.md`, `docs/*brief*`
   - **Research**: `docs/research*.md`, `docs/*research*`
   - **Project docs**: `docs/**/*.md` (detect brownfield vs greenfield)
   - For sharded docs (folder with index.md), load all files
   - Confirm findings with user — **MUST use `AskUserQuestion`**

4. **Read all discovered documents fully**

5. **Create initial output file**:
   - Create `docs/` directory if needed
   - Initialize `docs/prd.md` from `templates/prd-template.md`
   - Update frontmatter with `inputDocuments`

6. **Present to user** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📋 PRD Workflow initialized

   Mode: Create
   Context: {greenfield|brownfield}
   Documents found:
   - Brief: {path} ✓ / not found
   - Research: {N} files
   - Project docs: {N} files

   [C] Continue to discovery
   ```

## Completion Condition
When this step is complete, immediately load the routed next step from this step's process or Next section. Do not stop between this step and the selected next step.

## Next
Load `step-01-discovery.md`
