# Step 08 — Polish & Internal Validation

Optimize the document for flow, coherence, and information density.

## Rules
- Read the ENTIRE document before making changes
- Fix anti-patterns, not style preferences
- Validate traceability chain
- Use `team-pm` for quality review (unless `{economy_mode}`)

## Process

1. **Read complete document** from start to finish

2. **Information density check** — eliminate anti-patterns:
   - ❌ "The system will allow users to..." → ✅ "Users can..."
   - ❌ "It is important to note that..." → ✅ State directly
   - ❌ "In order to..." → ✅ "To..."
   - ❌ Filler, padding, conversational tone → ✅ Direct, dense

3. **Traceability validation**:
   - Vision → Success Criteria alignment
   - Success Criteria → User Journey coverage
   - User Journeys → FR mapping
   - Every FR traceable to a user need

4. **Completeness check**:
   - All required sections present
   - No placeholder text remaining
   - FRs cover all MVP scope items
   - NFRs cover all quality dimensions

5. **FR quality audit**:
   - No implementation leakage (technology names, libraries)
   - No vague terms in FRs (those belong in NFRs with metrics)
   - All FRs are testable capabilities
   - SMART criteria met

6. **Apply fixes** to the document directly

7. **Validate with `team-pm`** (unless `{economy_mode}`):
   - Overall quality assessment
   - Downstream readiness (can UX/Architecture work from this?)
   - Gap analysis

8. **Report** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   ✨ PRD Polished

   Density fixes: {N}
   Traceability: ✓ complete chain
   Completeness: ✓ all sections
   FR quality: ✓ no anti-patterns
   Downstream readiness: ✓

   [C] Continue — [A] Review changes
   ```

9. Update `stepsCompleted`

## Completion Condition
When this step is complete, immediately load and execute `step-09-complete.md`. Do not stop between this step and the next step.

## Next
Load `step-09-complete.md`
