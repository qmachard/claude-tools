# Step 01 — Gather Context

Search existing docs for content related to the user's prompt.

## Rules
- Only read docs that exist — skip missing ones gracefully
- NEVER invent FRs — only reference what's actually in the PRD
- Use `team-pm` for FR matching (unless `{economy_mode}`)
- Use `team-architect` for technical guidance (unless `{economy_mode}`)

## Process

1. **Search PRD** (`docs/prd.md`, if exists):
   - Search for FRs related to `{subject}` keywords
   - Extract matching FRs with their numbers and descriptions
   - Search user journeys that touch this area
   - Search NFRs that apply (performance, security, accessibility)
   - Store as `{prd_context}`

2. **Search Architecture** (`docs/architecture.md`, if exists):
   - Search for relevant tech decisions, patterns, boundaries
   - Extract dev guidance: naming conventions, file structure, libs to use
   - Identify which layers/boundaries this work touches
   - Store as `{arch_context}`

3. **Search Existing Epics** (`docs/epics.md` or GitHub):
   - List all existing epics with their scope and FRs
   - Check if `{subject}` fits within an existing epic
   - Check for overlap with existing epics
   - Get next available numbering
   - Store as `{epic_context}`

4. **Check for duplicates** (stories folder or GitHub):
   - Search existing stories for similar titles or scope
   - Flag potential duplicates

5. **Decide type** — based on context, NOT user prefix:
   - **Bug**: prompt clearly describes something broken
   - **Story**: `{subject}` fits within an existing epic, or is a focused single-dev task
   - **Epic**: `{subject}` covers a broad feature area with no existing epic covering it, spans multiple FRs
   - **Ambiguous?** Present reasoning and ask user — **MUST use `AskUserQuestion`**:
     ```
     This could be an epic (new feature area) or a story under Epic N: {title}.
     What fits better? [E] Epic — [S] Story under Epic N
     ```
   - Store as `{type}`

6. **Validate with `team-pm`** (unless `{economy_mode}`):
   - Is the type decision correct?
   - Are the matched FRs correct?
   - Any additional FRs that should be included?
   - Does this overlap with existing work?

7. **Present context** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🔍 Context found

   Type: {Epic|Story|Bug} {reasoning}

   PRD:
   - FRs matched: {list or "no PRD found"}
   - Journeys: {related journeys or "none"}
   - NFRs: {applicable NFRs or "none"}

   Architecture:
   - Patterns: {relevant patterns or "no architecture found"}
   - Tech: {relevant tech decisions}

   Existing work:
   - Parent epic: {epic or "New epic" or "Standalone"}
   - Duplicates: {none | potential matches}
   - Next number: {N.M or N}

   [C] Continue to draft — [A] Adjust type/context
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-02-draft.md`. Do not stop between this step and the next step.

## Next
Load `step-02-draft.md`
