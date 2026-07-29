# Step 03 — Validate & Finalize

Verify the CLAUDE.md is accurate, actionable, and not bloated.

## Rules
- Every command must be runnable
- Every convention must match actual codebase
- No stale or contradictory instructions
- Use `team-architect` for convention validation (unless `{economy_mode}`)

## Process

1. **Command validation**:
   - Verify all scripts in Quick Start exist in package.json / Makefile / etc.
   - Check no deprecated or renamed commands

2. **Convention validation**:
   - Sample 3-5 files per convention to verify it's actually followed
   - Flag conventions that contradict codebase reality
   - Remove conventions with < 50% adherence (they're aspirational, not real)

3. **Structure validation**:
   - Verify directory structure matches actual filesystem
   - Remove directories that don't exist
   - Add important directories that were missed

4. **Size check**:
   - Count lines — warn if > 150, error if > 300
   - Suggest trimming if too long (remove least actionable content)

5. **Divergence report** (if any):
   ```
   ⚠️ Divergences found between docs and reality:
   - {doc says X, code does Y} → used reality
   ```

6. **Write file**: Create or overwrite CLAUDE.md

7. **Summary**:
   ```
   ✅ CLAUDE.md {Created | Updated}

   Lines: {N}
   Sections: {N}
   Commands: {N} validated ✓
   Conventions: {N} verified against codebase ✓
   {if divergences}Divergences: {N} (reality used){/if}
   {if update}Manual sections preserved: {N}{/if}

   💡 Run /workflow-upsert-claude-md after major architecture changes.
   💡 Update docs with /workflow-update-prd or /workflow-update-architecture first.
   ```

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
