# Step 01 — Validate Prerequisites

Extract all requirements from input documents to feed epic/story design.

## Rules
- PRD is REQUIRED — abort if not found
- Architecture and UX are optional but enhance quality
- Extract EVERY requirement — missing one means missing stories

## Process

1. **Find documents**:
   - **PRD**: Use provided path. If not found, search: `docs/prd.md`, `docs/prd/*.md`
   - **Architecture**: Search `docs/architecture.md`, `docs/architecture/*.md`
   - **UX Design**: Search `docs/ux.md`, `docs/ux-design.md`, `docs/ux/*.md`
   - Store found paths in `{input_documents}`

2. **Read all documents**: Read each found document fully

3. **Extract requirements** — use `team-pm` agent (unless `{economy_mode}`):
   - **Functional Requirements (FRs)**: Numbered list — `FR1: description`
   - **Non-Functional Requirements (NFRs)**: Numbered list — `NFR1: description`
   - **Additional Requirements**: Any requirements not fitting FR/NFR
   - Store in `{requirements}`

4. **Initialize output file**:
   - Create `docs/` directory if needed
   - Copy template from `templates/epics-template.md`
   - Replace `{{project_name}}` with project name (inferred from PRD title or directory)
   - Replace `{{fr_list}}`, `{{nfr_list}}`, `{{additional_requirements}}` with extracted requirements

5. **Present to user** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📄 Documents found:
   - PRD: {path} ✓
   - Architecture: {path} ✓ / not found
   - UX Design: {path} ✓ / not found

   📋 Requirements extracted:
   - {N} Functional Requirements
   - {N} Non-Functional Requirements
   - {N} Additional Requirements

   [C] Continue — [E] Edit requirements
   ```

6. Wait for user confirmation (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**

## Completion Condition
When this step is complete, immediately load and execute `step-02-design-epics.md`. Do not stop between this step and the next step.

## Next
Load `step-02-design-epics.md`
