# Step 04 — Final Validation

Verify completeness and quality of all epics and stories.

## Rules
- Every FR must be covered by at least one story
- Every story must be independently implementable
- NEVER skip validation

## Process

1. **FR Coverage Check** — use `team-pm` agent (unless `{economy_mode}`):
   - Verify every FR maps to at least one story
   - Flag any gaps
   - If gaps found → suggest additional stories

2. **Story Quality Check**:
   - [ ] Each story completable by single developer
   - [ ] Each story has clear, testable AC
   - [ ] No forward dependencies within an epic
   - [ ] Story sizing is reasonable (not too large, not too small)
   - [ ] Dev notes reference relevant files/patterns

3. **Epic Structure Check**:
   - [ ] Each epic delivers user value
   - [ ] Epic ordering respects dependencies
   - [ ] 3-8 stories per epic

4. **Dependency Check** — use `team-architect` agent (unless `{economy_mode}`):
   - Validate cross-epic dependencies are explicit
   - Check for circular dependencies
   - Verify dependency order is achievable

5. **Artifact Check**:
   - [ ] `{output_file}` complete with all epics and stories
   - [ ] All story files/issues created
   - [ ] `{sprint_status_file}` generated
   - [ ] FR coverage map is 100%

6. **Report**:
   ```
   ✅ Validation Complete

   Epics: {N}
   Stories: {N}
   FR Coverage: {N}/{N} (100%)

   Artifacts:
   - {output_file} ✓
   - {stories_folder}/ ({N} files) ✓  # or {N} GitHub issues ✓
   - {sprint_status_file} ✓
   ```

7. If any check fails → fix and re-validate (unless `{auto_mode}`, then report only)

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
