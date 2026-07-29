# Step 00 — Initialize

## Rules
- PRD MUST exist — this is an update, not a create
- Parse the existing PRD to understand what was planned
- Identify all available sources of truth

## Process

1. **Parse input**: Extract PRD path and flags from `$ARGUMENTS`
   - Default path: `docs/prd.md`

2. **Validate PRD exists**:
   - If not found → "No PRD found. Use `/workflow-create-prd` first."
   - Read the full document including frontmatter

3. **Parse PRD sections** — extract what's currently documented:
   - **Vision & Summary**: Core value proposition, differentiator, target users
   - **Success Criteria**: Metrics and targets
   - **Scope**: MVP / Growth / Vision boundaries
   - **User Journeys**: All mapped journeys and user types
   - **Functional Requirements**: All FRs by capability area
   - **Non-Functional Requirements**: All NFRs by category
   - **Domain Requirements**: Compliance, regulatory (if present)
   - Store as `{prd_content}` for comparison

4. **Discover sources of truth**:
   - **Stories/Epics**: `docs/stories/`, `docs/epics/`, `docs/*stories*`, `docs/*epics*`
   - **Architecture**: `docs/architecture.md`
   - **Codebase**: `package.json`, `src/`, route files, schema files
   - **Git history**: commits since last PRD update (from frontmatter date or git blame)
   - **GitHub issues**: Check `.claude/project.json` for GitHub config

5. **Show summary**:
   ```
   🔄 Update PRD initialized

   Document: {prd_path}
   Last updated: {date}
   FRs documented: {N}
   NFRs documented: {N}
   Flags: [active flags]

   Sources found:
   - Stories: {N} files / GitHub issues
   - Architecture: ✓ / not found
   - Codebase: {framework/stack detected}
   - Git commits since last update: {N}

   Starting reality scan...
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-01-scan.md`. Do not stop between this step and the next step.

## Next
Load `step-01-scan.md`
