# Step 06 — Architecture Validation

Validate coherence, completeness, and implementation readiness.

## Rules
- NEVER skip validation
- Use `team-architect` for coherence check (unless `{economy_mode}`)
- Use `team-pm` for requirements coverage (unless `{economy_mode}`)

## Validation Checks

### 1. Coherence Validation
- All technology choices compatible (versions, integrations)
- Patterns align with technology stack
- Structure supports all decisions
- No contradictory decisions

### 2. Requirements Coverage
- Every FR has architectural support
- Every NFR is addressed (performance, security, scalability)
- Cross-cutting concerns are handled
- If epics: every epic is implementable with these decisions

### 3. Implementation Readiness
- All critical decisions documented with versions
- Patterns comprehensive enough to prevent agent conflicts
- Project structure complete and specific
- Examples provided for all major patterns

### 4. Gap Analysis
- **Critical**: Missing decisions that block implementation
- **Important**: Areas needing more detail
- **Nice-to-have**: Optional improvements

## Process

1. **Run all validation checks**
2. **Address critical gaps** — fix immediately with user
3. **Report important gaps** — fix or acknowledge
4. **Present validation results** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   ✅ Architecture Validation

   Coherence: ✓ All decisions compatible
   Coverage: ✓ {N}/{N} requirements covered
   Readiness: ✓ Implementation-ready
   Gaps: {N} critical / {N} important / {N} nice-to-have

   [C] Continue — [A] Address gaps
   ```

5. **Append to document**:
   ```markdown
   ## Architecture Validation
   ### Coherence Check
   ### Requirements Coverage
   ### Implementation Readiness
   ### Gap Analysis
   ### Architecture Completeness Checklist
   ```

6. Update frontmatter: `stepsCompleted: [0, 1, 2, 3, 4, 5, 6]`

## Completion Condition
When this step is complete, immediately load and execute `step-07-complete.md`. Do not stop between this step and the next step.

## Next
Load `step-07-complete.md`
