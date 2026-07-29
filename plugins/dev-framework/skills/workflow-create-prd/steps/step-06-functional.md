# Step 06 — Functional Requirements

Synthesize all discovery into the capability contract.

## Rules
- FRs define WHAT capabilities exist, NOT HOW to implement
- This is THE CAPABILITY CONTRACT: if it's not here, it won't be built
- Organize by capability area, NOT by technology layer
- Target 20-50 FRs for typical projects
- Use `team-pm` for completeness validation (unless `{economy_mode}`)

## FR Quality Standards

- Format: `FR#: [Actor] can [capability] [context/constraint]`
- Each FR is testable (you can verify it exists)
- Each FR is implementation-agnostic (could be built many ways)
- NO UI details, NO performance numbers, NO technology choices
- NO vague terms: "easy", "fast", "intuitive" → use NFRs for quality

**Anti-patterns**:
- ❌ "Users can toggle light/dark theme stored in LocalStorage" (implementation)
- ✅ "Users can customize appearance settings" (capability)
- ❌ "Fast loading time" (vague)
- ✅ Put in NFRs with specific metrics

## Process

1. **Extract capabilities** from ALL previous sections:
   - Executive Summary → core differentiator capabilities
   - Success Criteria → success-enabling capabilities
   - User Journeys → journey-revealed capabilities
   - Domain Requirements → compliance capabilities
   - Project-Type Requirements → platform capabilities
   - Scope → MVP capabilities (mark Growth/Vision as future)

2. **Organize by capability area** (5-8 areas typical):
   - ✅ "User Management" (not "Authentication System")
   - ✅ "Content Discovery" (not "Search Algorithm")

3. **Draft FRs**:
   ```markdown
   ## Functional Requirements

   ### {Capability Area}
   - FR1: {Actor} can {capability}
   - FR2: {Actor} can {capability}

   ### {Another Area}
   - FR3: {Actor} can {capability}
   ```

4. **Self-validate**:
   - Every MVP capability covered?
   - Domain requirements included as FRs?
   - Could a UX designer know what to design from FRs alone?
   - Could an architect know what to support?
   - Each FR could be implemented 5 different ways? (good = not prescriptive)

5. **Validate with `team-pm`** (unless `{economy_mode}`):
   - Completeness check against journeys and scope
   - Quality check: WHAT not HOW
   - Traceability: every FR traces to a user need

6. **Present** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📋 Functional Requirements

   {N} FRs across {N} capability areas
   Coverage: {assessment}

   ⚠️ This is the capability contract. Anything not here won't be built.

   [C] Continue — [A] Adjust
   ```

7. **Append to document**, update `stepsCompleted`

## Completion Condition
When this step is complete, immediately load and execute `step-07-nonfunctional.md`. Do not stop between this step and the next step.

## Next
Load `step-07-nonfunctional.md`
