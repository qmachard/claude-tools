# Step 05 — Validate

Verify implementation meets all acceptance criteria. Run quality checks.

## Rules
- NEVER claim checks pass when they don't
- Verify EACH acceptance criterion explicitly
- Fix failures on your code — report failures on unrelated code

## Process

1. **Run validation suite**:
   - Typecheck: `npm run typecheck` / `tsc --noEmit`
   - Lint: `npm run lint`
   - Tests: `npm run test`
   - Fix failures, re-run

2. **AC verification** — for each acceptance criterion:
   ```
   | AC | Status | Evidence |
   |----|--------|----------|
   | AC1: [description] | ✓/✗ | [how verified] |
   | AC2: [description] | ✓/✗ | [how verified] |
   ```

3. **Validate with `team-pm`** (Agent, subagent_type: `team-pm`) — unless economy mode:
   - Cross-check: does the implementation actually satisfy each AC?
   - Flag any gaps between story spec and what was built

4. **Self-audit checklist**:
   - [ ] All planned files modified/created
   - [ ] No unplanned files touched
   - [ ] No TODO/FIXME left behind
   - [ ] No console.log/debug statements left
   - [ ] All AC verified

5. **If failures**: fix and re-validate (max 3 attempts, then ask user — **MUST use `AskUserQuestion`**)

## Completion Condition
When this step is complete, immediately follow the decision tree below and load the selected next step. Do not stop between this step and the selected next step.

## Next Decision Tree
- If `{examine_mode}` → load `step-06-review.md`
- Else → load `step-07-finish.md`
