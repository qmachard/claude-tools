# Step 02 — Starter Template Evaluation

Discover technical preferences and evaluate starter template options.

## Rules
- ALWAYS search the web to verify current versions — NEVER hardcode
- Consider UX requirements when selecting starter
- Use `data/project-types.csv` for project type detection

## Process

1. **Discover technical preferences** — **MUST use `AskUserQuestion`**:
   - Ask user about language, framework, database preferences
   - Check if any preferences already documented in project
   - Identify team experience level with different technologies

2. **Identify project type** from `data/project-types.csv`:
   - Match signals from PRD/context analysis
   - Determine primary technology domain

3. **Research current starters** — web search:
   - Search: `"{technology} starter template CLI latest"`
   - Search: `"{technology} production-ready boilerplate"`
   - For each promising option, verify maintenance status and versions

4. **Evaluate top options**:
   For each viable starter:
   - What architectural decisions it makes (styling, testing, build, structure)
   - What patterns it establishes
   - Current version and maintenance status
   - Compatibility with project requirements

5. **Present recommendation** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🧰 Starter Template Evaluation

   Project type: {type}
   Recommended: {starter_name}

   Decisions it makes for us:
   - {decision 1}
   - {decision 2}

   Init command: {command}

   [C] Continue — [A] Explore alternatives
   ```

6. **Append to document** when confirmed:
   ```markdown
   ## Starter Template
   ### Selected: {name}
   ### Initialization Command
   ### Architectural Decisions Provided
   ```

7. Update frontmatter: `stepsCompleted: [0, 1, 2]`

## Completion Condition
When this step is complete, immediately load and execute `step-03-decisions.md`. Do not stop between this step and the next step.

## Next
Load `step-03-decisions.md`
