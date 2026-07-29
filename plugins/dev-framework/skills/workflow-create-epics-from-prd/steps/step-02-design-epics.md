# Step 02 — Design Epics

Create user-value epics covering all requirements.

## Rules
- Epics represent USER VALUE, not technical layers
- Every FR MUST map to at least one epic
- NEVER start creating stories here — that's step-03

## Epic Design Principles

1. **User-Value First**: Each epic delivers tangible end-user value (NOT "Backend Setup" or "Database Layer")
2. **Requirements Grouping**: Group related FRs into coherent epics
3. **Incremental Delivery**: Epics should be deliverable independently when possible
4. **Logical Flow**: Order epics by natural dependencies and delivery sequence
5. **Right-Sized**: size epics by user value, not story count — with small (but not over-fragmented) stories an epic often holds ~5-8 (see step-03 Story Sizing; e.g. an auth epic ≈ 7). Split an epic only when it stops delivering a single coherent user value.

## Process

1. **Design epics** — use `team-pm` agent (unless `{economy_mode}`):
   - Analyze all FRs and group by user value
   - For each epic:
     ```
     ### Epic N: {title}
     Goal: {what user value this delivers}
     FRs covered: [FR1, FR3, FR7]
     Dependencies: [Epic M / none]
     ```
   - Store in `{epics}`

2. **Build FR coverage map**:
   ```
   | FR | Epic(s) | Status |
   |----|---------|--------|
   | FR1 | Epic 1, Epic 3 | ✓ Covered |
   | FR2 | — | ✗ UNCOVERED |
   ```
   - If any FR is uncovered → adjust epics until 100% coverage

3. **Validate with `team-architect`** (unless `{economy_mode}`):
   - Check technical feasibility of epic boundaries
   - Validate dependency ordering
   - Flag epics that are too large or too small

4. **Update output file**:
   - Replace `{{epics_list}}` with epic summary list
   - Replace `{{requirements_coverage_map}}` with coverage table
   - Create epic sections (empty story tables for now)

5. **Present to user** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🏗️ Epic Structure:

   Epic 1: {title} — {N} FRs
   Epic 2: {title} — {N} FRs
   ...

   FR Coverage: {N}/{total} ✓

   [C] Continue — [A] Adjust epics
   ```

6. Wait for user confirmation (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**

## Completion Condition
When this step is complete, immediately load and execute `step-03-create-stories.md`. Do not stop between this step and the next step.

## Next
Load `step-03-create-stories.md`
