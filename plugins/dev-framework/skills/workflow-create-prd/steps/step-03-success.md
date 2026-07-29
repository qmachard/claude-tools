# Step 03 — Success Criteria

Define measurable success criteria using SMART framework.

## Rules
- Every criterion MUST be measurable with specific metrics
- Cover user, business, and technical success
- NO vague terms: "good", "fast", "easy"

## Process

1. **Facilitate success criteria discovery**:
   - **User Success**: What measurable outcomes prove users love it?
   - **Business Success**: What metrics prove business viability?
   - **Technical Success**: What technical benchmarks must be met?

2. **Draft success criteria** — SMART format:
   ```markdown
   ## Success Criteria

   ### User Success Metrics
   - {metric}: {target} measured by {method}

   ### Business Success Metrics
   - {metric}: {target} measured by {method}

   ### Technical Success Metrics
   - {metric}: {target} measured by {method}
   ```

3. **Validate with `team-pm`** (unless `{economy_mode}`):
   - Are all criteria measurable?
   - Do they align with the vision?
   - Any missing dimensions?

4. **Present and refine** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🎯 Success Criteria

   User: {N} metrics
   Business: {N} metrics
   Technical: {N} metrics

   [C] Continue — [A] Adjust
   ```

5. **Append to document**, update `stepsCompleted`

## Completion Condition
When this step is complete, immediately load and execute `step-04-journeys.md`. Do not stop between this step and the next step.

## Next
Load `step-04-journeys.md`
