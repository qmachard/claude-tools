# Step 04 — User Journeys

Map comprehensive user journeys that reveal all product capabilities.

## Rules
- Journeys must cover ALL user types from executive summary
- Narrative style — tell the user's story
- Journeys feed directly into functional requirements
- Each journey reveals capabilities the product must have

## Process

1. **Identify journey scope**:
   - One journey per user type minimum
   - Cover: first-time experience, core workflow, edge cases
   - Include happy path AND error/recovery paths

2. **Draft journeys collaboratively**:
   For each user type, facilitate the journey:
   ```markdown
   ## User Journeys

   ### Journey 1: {User Type} — {Journey Title}

   **Context**: {when and why this user arrives}

   **Flow**:
   1. {User action} → {System response}
   2. {User action} → {System response}
   ...

   **Success outcome**: {what success looks like}
   **Error recovery**: {what happens when things go wrong}
   **Capabilities revealed**: {list of capabilities this journey requires}
   ```

3. **Validate journey coverage**:
   - Every user type has at least one journey
   - Core product value is demonstrated
   - Edge cases and errors addressed
   - Capabilities list is comprehensive

4. **Present and refine** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🗺️ User Journeys

   {N} journeys mapped for {N} user types
   Capabilities revealed: {N}

   [C] Continue — [A] Adjust
   ```

5. **Append to document**, update `stepsCompleted`

## Completion Condition
When this step is complete, immediately load and execute `step-05-requirements.md`. Do not stop between this step and the next step.

## Next
Load `step-05-requirements.md`
