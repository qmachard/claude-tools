# Step 02 — Compare & Detect Divergences

Compare documented architecture vs actual codebase. Surface every difference.

## Rules
- Be thorough — missed divergences mean the doc stays wrong
- Classify each divergence by category and severity
- Use `team-architect` for deep analysis (unless `{economy_mode}`)

## Divergence Classification

### By Type
- **Changed**: Documented one way, implemented differently
- **Missing**: Documented but not implemented (yet or dropped)
- **Emergent**: Implemented but not documented (new decisions)
- **Outdated**: Documented version/detail no longer accurate

### By Severity
- **Breaking**: Contradicts the doc — would mislead future development
- **Significant**: Notable difference that affects understanding
- **Minor**: Small drift, cosmetic or version bumps

## Process

1. **Compare each category** systematically:

   ### Tech Stack
   - For each documented dependency: is it actually used? Same version?
   - Any new dependencies not in the doc?
   - Any documented dependencies removed?

   ### Decisions
   - For each documented decision: does the code reflect it?
   - Any undocumented architectural decisions visible in code?
   - Any decisions that were reversed during implementation?

   ### Patterns
   - For each documented pattern: is it consistently followed?
   - Any patterns that evolved (e.g., started camelCase, switched to snake_case)?
   - Any new patterns that emerged?

   ### Structure
   - Compare documented tree vs actual tree
   - New directories/files not in the plan?
   - Planned directories that don't exist?
   - Organization that shifted?

   ### Boundaries
   - Do API boundaries match?
   - Are service boundaries as documented?
   - Did data access patterns change?

2. **Build divergence table**:
   ```
   | # | Category | Type | Severity | Documented | Actual | Section |
   |---|----------|------|----------|------------|--------|---------|
   | 1 | Tech     | Changed | Breaking | Prisma 5.x | Drizzle 0.30 | Starter Template |
   | 2 | Pattern  | Emergent | Significant | — | API uses tRPC internally | API & Communication |
   | 3 | Structure| Changed | Minor | src/services/ | src/lib/services/ | Project Structure |
   ```

3. **Present divergences** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🔍 Divergence Report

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
