# Step 04 — Implementation Patterns & Consistency Rules

Define patterns that prevent AI agent conflicts during implementation.

## Rules
- Focus on WHERE agents could make DIFFERENT choices
- Concrete examples for every pattern
- Patterns must align with chosen tech stack

## Conflict Categories

### Naming Patterns
- **Database**: table naming (plural/singular), column naming (snake/camel), FK format, index naming
- **API**: endpoint naming (plural/singular), parameter format, query params, headers
- **Code**: component naming, file naming, function naming, variable naming

### Structure Patterns
- **Tests**: co-located vs separate `__tests__/` directory
- **Components**: by feature vs by type
- **Services**: repository pattern, service layer organization
- **Config**: file locations, env organization

### Format Patterns
- **API responses**: wrapper format `{data, error}` vs direct
- **Errors**: error structure, status codes, messages
- **Dates**: ISO strings vs timestamps
- **JSON fields**: snake_case vs camelCase

### Communication Patterns
- **Events**: naming convention (user.created vs UserCreated)
- **State**: immutable updates vs direct mutation, action naming
- **Logging**: format, levels, structured vs unstructured

### Process Patterns
- **Error handling**: global strategy, boundaries, user-facing messages
- **Loading states**: naming, global vs local
- **Validation**: timing (client/server), methods, error display

## Process

1. **Identify conflict points** relevant to the chosen tech stack
2. **Facilitate decisions** for each category with options and trade-offs
3. **Use `team-architect`** to validate pattern coherence (unless `{economy_mode}`)

4. **Present patterns** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📏 Implementation Patterns

   Naming: {summary}
   Structure: {summary}
   Formats: {summary}
   Communication: {summary}
   Process: {summary}

   [C] Continue — [A] Adjust patterns
   ```

5. **Append to document**:
   ```markdown
   ## Implementation Patterns & Consistency Rules
   ### Naming Patterns
   ### Structure Patterns
   ### Format Patterns
   ### Communication Patterns
   ### Process Patterns
   ### Enforcement Guidelines
   ```

6. Update frontmatter: `stepsCompleted: [0, 1, 2, 3, 4]`

## Completion Condition
When this step is complete, immediately load and execute `step-05-structure.md`. Do not stop between this step and the next step.

## Next
Load `step-05-structure.md`
