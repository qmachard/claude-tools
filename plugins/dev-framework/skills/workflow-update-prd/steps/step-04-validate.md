# Step 04 — Validate Updated PRD

Verify the updated PRD is coherent, maintains quality, and stays useful for downstream consumers.

## Rules
- Use `team-pm` for quality validation (unless `{economy_mode}`)
- Check for regressions introduced by updates
- Verify traceability chain is intact
- Apply quality standards from PRD purpose doc

## Process

1. **Traceability check**:
   - Vision → Success Criteria: still aligned?
   - Success Criteria → User Journeys: all metrics supported by journeys?
   - User Journeys → FRs: all journey capabilities have FRs?
   - Every FR traceable to a user need?
   - No orphaned FRs (FR with no journey or scope backing)

2. **FR quality audit**:
   - All FRs state WHAT not HOW (no implementation leakage)
   - All FRs are testable capabilities
   - No vague terms ("easy", "fast", "intuitive")
   - FR numbering is consistent (no gaps from removals)
   - New FRs follow same quality standards as originals

3. **NFR quality audit**:
   - All NFRs have specific metrics and measurement methods
   - Updated targets are realistic (validated by architecture)
   - No unmeasurable claims

4. **Coherence check**:
   - Read the full updated document
   - Check for internal contradictions (e.g., scope says deferred but FR still lists it)
   - Verify all cross-references are valid
   - Scope boundaries match FR list

5. **TODO audit**:
   - List all TODO items flagged during update
   - Verify each is actionable and clear
   - Suggest priority order

6. **Validate with `team-pm`** (unless `{economy_mode}`):
   - Does the updated PRD still serve as a clear capability contract?
   - Could a new team member understand the product from this PRD alone?
   - Any gaps that would block UX, architecture, or story creation?

7. **Summary**:
   ```
   ✅ PRD Reconciliation Complete

   Document: {prd_path}
   Divergences found: {N}
   Divergences resolved: {N}
   TODOs flagged: {N}
   Traceability: ✓ / ⚠️ {issues}
   FR quality: ✓ / ⚠️ {issues}

   Changes:
   - FRs added: {N} / modified: {N} / removed: {N}
   - NFRs updated: {N}
   - Scope adjusted: {yes/no}
   - Journeys updated: {N}

   {if TODOs}
   Outstanding TODOs (reality should change):
   - {TODO 1}
   - {TODO 2}
   {/if}

   💡 Run /workflow-update-prd periodically to keep the PRD in sync.
   ```

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
