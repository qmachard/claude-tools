# Step 04 — Validate Updated Document

Verify the updated architecture document is coherent and accurate.

## Rules
- Use `team-architect` for coherence validation (unless `{economy_mode}`)
- Check for internal contradictions introduced by updates
- Verify TODOs are actionable

## Process

1. **Coherence check**:
   - Read the full updated document
   - Check for internal contradictions (e.g., section A says REST, section B references GraphQL types)
   - Verify all cross-references are still valid
   - Check that patterns still align with updated tech stack

2. **TODO audit**:
   - List all TODO items flagged during update
   - Verify each is actionable and clear
   - Suggest priority order

3. **Completeness check**:
   - Are all major sections still present?
   - Any sections that became empty after updates?
   - Any dangling references to removed decisions?

4. **Validate with `team-pm`** (unless `{economy_mode}`):
   - Does the updated architecture still cover all requirements?
   - Any requirement gaps introduced by changes?

5. **Summary**:
   ```
   ✅ Architecture Reconciliation Complete

   Document: {arch_path}
   Divergences found: {N}
   Divergences resolved: {N}
   TODOs flagged: {N}
   Coherence: ✓ / ⚠️ {issues}

   Changes:
   - Sections updated: {list}
   - Sections added: {list}
   - Sections removed: {list}

   {if TODOs}
   Outstanding TODOs (code should change):
   - {TODO 1}
   - {TODO 2}
   {/if}

   💡 Run /update-architecture periodically to keep the doc in sync.
   ```

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
