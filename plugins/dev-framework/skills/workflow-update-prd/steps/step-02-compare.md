# Step 02 — Compare & Detect Divergences

Compare PRD vs reality (stories + architecture + code). Surface every difference.

## Rules
- Be thorough — missed divergences mean the PRD stays wrong
- Classify each divergence by category and severity
- Use `team-pm` for FR/NFR analysis (unless `{economy_mode}`)

## Divergence Classification

### By Type
- **Changed**: PRD says one thing, reality is different
- **Missing**: In PRD but not implemented/planned (dropped or deferred)
- **Emergent**: Implemented or planned but not in PRD (new capabilities)
- **Outdated**: PRD detail no longer accurate (metrics, targets, dates)

### By Severity
- **Breaking**: Contradicts the PRD — would mislead downstream work (UX, architecture, stories)
- **Significant**: Notable difference that affects understanding
- **Minor**: Small drift, cosmetic or wording

## Process

1. **Compare each PRD category** systematically:

   ### Scope
   - MVP boundaries match what's actually being built?
   - Features moved between MVP/Growth/Vision phases?
   - New features added that aren't in any phase?

   ### Functional Requirements
   - For each documented FR: is it implemented? In a story? Modified?
   - New capabilities in stories/code not covered by any FR?
   - FRs that were split into multiple stories (scope expanded)?
   - FRs that were simplified during implementation?
   - FRs with no story and no code (orphaned)?

   ### Non-Functional Requirements
   - Architecture decisions that changed NFR targets?
   - Performance targets proved unrealistic?
   - New quality attributes emerged (e.g., added i18n)?
   - Security requirements changed based on implementation?

   ### User Journeys
   - New user types discovered during story creation?
   - Journey flows that changed based on implementation?
   - Error/recovery paths that emerged?

   ### Success Criteria
   - Metrics that need adjustment based on reality?
   - New success dimensions discovered?
   - Original targets still realistic?

   ### Domain Requirements
   - New compliance needs discovered during implementation?
   - Regulatory requirements clarified or changed?

2. **Build divergence table**:
   ```
   | # | Category | Type | Severity | PRD Says | Reality | Source |
   |---|----------|------|----------|----------|---------|--------|
   | 1 | FR | Emergent | Significant | — | Users can export data as CSV | Story E2-S3 |
   | 2 | NFR | Changed | Breaking | <200ms API | <500ms realistic | Architecture |
   | 3 | Scope | Missing | Significant | Social login in MVP | Deferred to Growth | Stories |
   ```

3. **Present divergences** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🔍 PRD Divergence Report

   Found: {N} divergences
   - {N} breaking / {N} significant / {N} minor
   - {N} changed / {N} missing / {N} emergent / {N} outdated

   {divergence table}

   [C] Continue to update — [D] Details on specific divergence
   ```

4. Store as `{divergences}` for update step

## Completion Condition
When this step is complete, immediately load and execute `step-03-update.md`. Do not stop between this step and the next step.

## Next
Load `step-03-update.md`
