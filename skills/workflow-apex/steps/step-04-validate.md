# Step 04 — Validate

Self-check. Run tests, verify acceptance criteria, audit quality.

## Rules
- NEVER claim checks pass when they don't
- Always run typecheck/lint/tests
- Always verify each AC explicitly
- Fix failures before proceeding

## Process

1. **Discover commands**: check package.json for available scripts
2. **Run validation suite** (in order):
   - Typecheck: `npm run typecheck` / `tsc --noEmit`
   - Lint: `npm run lint`
   - Existing tests: `npm run test`
3. **Fix failures** on code YOU changed — report failures on unrelated code
4. **Self-audit checklist**:
   - [ ] All planned files were modified/created
   - [ ] No unplanned files were touched
   - [ ] Each AC is met (check one by one)
   - [ ] No TODO/FIXME left behind
   - [ ] No console.log/debug statements left
5. **Validate with `team-pm`** (Agent, subagent_type: `team-pm`, **`run_in_background: false`**) — unless economy mode:
   - Verify acceptance criteria are actually met against the code
   - Flag any gaps between spec and implementation
6. **Format code** if formatter available
7. **Present results**

## Critical
- If `{teams_mode}`: the execution workflow has already returned — its per-task verdicts are input here, not a substitute for running the real validation suite

## Completion Condition
When this step is complete, immediately follow the decision tree below and load the selected next step. Do not stop between this step and the selected next step.

## Next Decision Tree
- If `{test_mode}` → load `step-07-tests.md`
- If `{examine_mode}` → load `step-05-examine.md`
- If not `{auto_mode}` → ask user what to do next — **MUST use `AskUserQuestion`**
- Else → load `step-09-finish.md` (if `{pr_mode}`) or complete
