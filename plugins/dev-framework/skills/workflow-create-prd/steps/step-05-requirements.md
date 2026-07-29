# Step 05 — Domain & Project-Type Requirements

Add domain-specific and project-type-specific requirements. Conditional steps merged.

## Rules
- ONLY generate domain section if complexity is medium or high
- Use CSV data for domain-specific compliance requirements
- Project-type requirements guide what sections are relevant

## Process

### Domain Requirements (conditional)

1. **Check classification**: If `{domain}` complexity is "low" or "general" → skip to project-type
2. **Load `data/domain-complexity.csv`** for domain-specific concerns
3. **Research domain requirements** — web search if needed:
   - Compliance requirements (HIPAA, PCI, GDPR, etc.)
   - Industry-specific standards
   - Regulatory constraints
4. **Draft domain section**:
   ```markdown
   ## Domain Requirements

   ### Compliance & Regulatory
   - {requirement}: {standard/regulation}

   ### Domain-Specific Constraints
   - {constraint}: {impact on product}

   ### Industry Standards
   - {standard}: {how it applies}
   ```

### Project-Type Requirements

5. **Load `data/project-types.csv`** for project-type guidance
6. **Draft project-type section** based on key questions from CSV:
   ```markdown
   ## Project-Type Requirements

   ### {Project Type} Specific
   - {requirement based on project type key questions}
   ```

### Innovation Analysis (conditional)

7. **Check for innovation signals** from `project-types.csv` `innovation_signals`
8. If innovation detected:
   ```markdown
   ## Innovation Analysis
   - {what's novel}: {competitive advantage}
   ```

### Scoping

9. **Define MVP boundaries**:
   ```markdown
   ## Product Scope

   ### MVP (Phase 1)
   - {core capabilities}

   ### Growth (Phase 2)
   - {expansion capabilities}

   ### Vision (Phase 3)
   - {full vision capabilities}
   ```

10. **Present and refine** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
    ```
    📐 Requirements & Scope

    Domain: {section added / skipped}
    Project-type: {N} requirements
    Innovation: {section added / skipped}
    Scope: MVP / Growth / Vision defined

    [C] Continue — [A] Adjust
    ```

11. **Append to document**, update `stepsCompleted`

## Completion Condition
When this step is complete, immediately load the routed next step from this step's process or Next section. Do not stop between this step and the selected next step.

## Next
Load `step-06-functional.md`
