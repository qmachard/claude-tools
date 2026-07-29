# Step 02 — Vision & Executive Summary

Discover product vision, differentiator, and generate the executive summary.

## Rules
- Facilitate discovery of vision — don't impose one
- Differentiator must be concrete, not generic
- Executive summary is for BOTH humans and AI agents

## Process

1. **Vision discovery** — collaborative conversation:
   - What does success look like in 1 year?
   - What's the one thing that makes this different?
   - Who are the primary users? Secondary?
   - What's the core value proposition?

2. **Draft executive summary**:
   ```markdown
   ## Executive Summary

   ### Vision
   {one paragraph — the world this product creates}

   ### Differentiator
   {what makes this unique — concrete, not "easy to use"}

   ### Target Users
   - **Primary**: {who} — {why they care}
   - **Secondary**: {who} — {why they care}

   ### Core Value Proposition
   {the promise to users — specific and measurable}
   ```

3. **Present and refine** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📝 Executive Summary drafted

   Vision: {one-liner}
   Differentiator: {one-liner}
   Users: {primary}, {secondary}

   [C] Continue — [A] Adjust
   ```

4. **Append to document**, update `stepsCompleted`

## Completion Condition
When this step is complete, immediately load and execute `step-03-success.md`. Do not stop between this step and the next step.

## Next
Load `step-03-success.md`
