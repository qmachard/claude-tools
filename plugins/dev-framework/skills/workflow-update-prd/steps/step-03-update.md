# Step 03 — Update PRD

Resolve each divergence and update the PRD document.

## Rules
- NEVER silently change the PRD — user approves each resolution — **MUST use `AskUserQuestion`**
- Breaking divergences MUST be explicitly resolved
- In `{auto_mode}`: auto-approve minor/significant, confirm breaking only
- Preserve document structure, formatting, and quality standards
- Maintain traceability chain after updates
- Apply PRD quality standards from `data/prd-purpose.md` (via create-prd)

## Resolution Options

For each divergence:
- **Update PRD** → Change the PRD to match reality (most common)
- **Flag as TODO** → Reality should change to match the PRD (add TODO note)
- **Acknowledge** → Document the intentional deviation with rationale
- **Skip** → Leave as-is for now

## Process

1. **Process breaking divergences first**:
   For each:
   ```
   ⚠️ Breaking Divergence #{N}

   Category: {category}
   PRD says: {what the PRD says}
   Reality: {what stories/code/architecture show}
   Source: {where the divergence was detected}

   [U] Update PRD to match reality
   [T] Flag as TODO (reality should change)
   [A] Acknowledge deviation
   [S] Skip
   ```

2. **Process significant divergences**:
   - In `{auto_mode}`: auto-update PRD to match reality, show summary
   - Otherwise: same resolution flow as breaking

3. **Process minor divergences**:
   - In `{auto_mode}`: auto-update silently
   - Otherwise: batch present with option to review individually

4. **Process emergent items** (capabilities not in PRD):
   - Generate new FR entries following quality standards:
     - Format: `FR#: [Actor] can [capability]`
     - WHAT not HOW — no implementation details
     - Testable and implementation-agnostic
   ```
   🆕 Emergent Capability

   What: {description}
   Source: {story/code that reveals it}
   Suggested FR: {drafted FR}
   Capability area: {existing or new area}

   [A] Add to PRD — [S] Skip
   ```

5. **Process missing items** (in PRD but not in reality):
   ```
   ❓ Unrealized Requirement

   FR: {what was planned}
   Status: No story, no code

   [D] Defer to Growth/Vision phase
   [R] Remove from PRD (dropped)
   [K] Keep as-is (planned for later)
   [T] Flag as TODO
   ```

6. **Apply all approved changes** to PRD:
   - Update existing FRs with revised wording
   - Add new FRs for emergent capabilities
   - Update NFRs with realistic targets
   - Adjust scope boundaries (MVP/Growth/Vision)
   - Update user journeys if flows changed
   - Revise success criteria if targets adjusted
   - Update frontmatter:
     ```yaml
     lastReconciliation: {date}
     divergencesResolved: {N}
     ```

7. **Show update summary**:
   ```
   📝 PRD Updated

   Resolved: {N}/{total} divergences
   - {N} PRD updated to match reality
   - {N} flagged as TODO
   - {N} acknowledged deviations
   - {N} skipped
   - {N} emergent FRs added
   - {N} FRs deferred/removed
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-04-validate.md`. Do not stop between this step and the next step.

## Next
Load `step-04-validate.md`
