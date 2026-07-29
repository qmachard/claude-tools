# Step 03 — Update Architecture Document

Resolve each divergence and update the architecture document.

## Rules
- NEVER silently change the doc — user approves each resolution — **MUST use `AskUserQuestion`**
- Breaking divergences MUST be explicitly resolved
- In `{auto_mode}`: auto-approve minor/significant, confirm breaking only
- Preserve document structure and formatting

## Resolution Options

For each divergence:
- **Update doc** → Change the doc to match the code (most common)
- **Flag as TODO** → Code should be changed to match the doc (add a TODO note)
- **Acknowledge** → Document the intentional deviation with rationale
- **Skip** → Leave as-is for now

## Process

1. **Process breaking divergences first** — **MUST use `AskUserQuestion`**:
   For each:
   ```
   ⚠️ Breaking Divergence #{N}

   Category: {category}
   Documented: {what the doc says}
   Actual: {what the code does}
   Section: {which doc section}

   [U] Update doc to match code
   [T] Flag as TODO (code should change)
   [A] Acknowledge deviation
   [S] Skip
   ```

2. **Process significant divergences**:
   - In `{auto_mode}`: auto-update doc to match code, show summary
   - Otherwise: same resolution flow as breaking

3. **Process minor divergences**:
   - In `{auto_mode}`: auto-update silently
   - Otherwise: batch present with option to review individually

4. **Process emergent items** (undocumented decisions):
   - Generate new documentation section for each
   - Present for approval:
   ```
   🆕 Emergent Decision

   What: {description of undocumented decision}
   Evidence: {files/patterns that show this}
   Suggested doc section: {where to add it}

   [A] Add to doc — [S] Skip
   ```

5. **Process missing items** (documented but not implemented):
   ```
   ❓ Missing Implementation

   Documented: {what was planned}
   Status: Not found in codebase

   [R] Remove from doc (dropped/deferred)
   [K] Keep in doc (planned for later)
   [T] Flag as TODO
   ```

6. **Apply all approved changes** to `docs/architecture.md`:
   - Edit existing sections with updated content
   - Add new sections for emergent decisions
   - Add TODO markers where flagged
   - Remove or mark deferred items
   - Update frontmatter:
     ```yaml
     lastUpdated: {date}
     lastReconciliation: {date}
     divergencesResolved: {N}
     ```

7. **Show update summary**:
   ```
   📝 Architecture Updated

   Resolved: {N}/{total} divergences
   - {N} doc updated to match code
   - {N} flagged as TODO
   - {N} acknowledged deviations
   - {N} skipped
   - {N} emergent decisions added
   - {N} missing items removed/deferred
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-04-validate.md`. Do not stop between this step and the next step.

## Next
Load `step-04-validate.md`
