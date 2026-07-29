# Step 05 — Project Structure & Boundaries

Define complete project directory structure and architectural boundaries.

## Rules
- Create COMPLETE, SPECIFIC project tree — not generic placeholders
- Map requirements/epics to specific directories
- Boundaries must be clear enough for agents to implement independently

## Process

1. **Map requirements to components**:
   - If epics exist: `Epic N → {module/directory}`
   - If FRs only: `FR Category → {module/directory}`
   - Identify shared components and cross-cutting concerns

2. **Define complete directory structure** based on tech stack and patterns:
   - Root config files
   - Source code organization (features, shared, core)
   - Test organization
   - Build/distribution
   - Static assets

3. **Define architectural boundaries**:
   - **API boundaries**: endpoints, internal services, auth layers
   - **Component boundaries**: frontend communication, state management
   - **Data boundaries**: schema, access patterns, caching
   - **Integration points**: external services, third-party APIs

4. **Create requirements-to-structure mapping**:
   ```
   Epic/Feature: User Management
   - Components: src/components/features/users/
   - Services: src/services/users/
   - API: src/app/api/users/
   - Tests: tests/features/users/
   ```

5. **Present structure** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📁 Project Structure

   {complete directory tree}

   Boundaries: {N} defined
   Feature mappings: {N} features mapped

   [C] Continue — [A] Adjust structure
   ```

6. **Append to document**:
   ```markdown
   ## Project Structure & Boundaries
   ### Complete Directory Structure
   ### Architectural Boundaries
   ### Requirements to Structure Mapping
   ### Integration Points
   ```

7. Update frontmatter: `stepsCompleted: [0, 1, 2, 3, 4, 5]`

## Completion Condition
When this step is complete, immediately load and execute `step-06-validate.md`. Do not stop between this step and the next step.

## Next
Load `step-06-validate.md`
