# Step 09 — Complete

Finalize the PRD and suggest next steps.

## Process

1. **Update frontmatter**:
   ```yaml
   stepsCompleted: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
   status: complete
   completedAt: {date}
   ```

2. **Summary**:
   ```
   📋 PRD Complete: {project_name}

   ✓ Discovery         ✓ Vision & Summary
   ✓ Success Criteria   ✓ User Journeys
   ✓ Requirements       ✓ Functional Reqs
   ✓ Non-Functional     ✓ Polished

   Output: docs/prd.md
   FRs: {N} across {N} capability areas
   NFRs: {N} across {N} categories
   Journeys: {N} mapped

   Next steps:
   - /workflow-create-prd --validate  → validate against quality standards
   - /workflow-create-architecture    → design technical architecture
   - /workflow-create-epics-and-stories → break down into implementable stories
   ```

3. **Remind user**: The PRD is the foundation. All design, architecture, and development traces back to it. Update as needed during planning.

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
