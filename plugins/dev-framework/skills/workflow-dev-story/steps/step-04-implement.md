# Step 04 — Implement

Execute the plan task by task. Red-green-refactor cycle.

## Rules
- Follow the plan — don't deviate
- Read files BEFORE editing
- One task at a time, mark complete before moving on
- Commit after each task (if `{branch_mode}`) with gitmoji format

---

## Solo Mode (default)

For each task, in order:

1. **Mark in-progress**: TaskUpdate status
2. **Write tests first** (if `{test_mode}`): Cover the task's AC
3. **Implement**: Make planned changes
4. **Run tests**: Ensure they pass
5. **Mark complete**: TaskUpdate status
6. **Commit** (if `{branch_mode}`):
   ```
   git add <files> && git commit -m "<gitmoji> <description>"
   ```

Rules:
- Follow existing codebase patterns
- NO extras beyond what's planned
- Use `Edit` for targeted changes
- NEVER proceed with failing tests

---

## Team Mode (`{teams_mode}`)

You are the team lead — NEVER implement code yourself.

### Agent Selection

| Task Type | Agent | subagent_type |
|-----------|-------|---------------|
| Frontend (components, pages, CSS, hooks) | dev-front | `team-dev-front` |
| Backend (API, DB, services, auth) | dev-back | `team-dev-back` |
| Full-stack or ambiguous | dev | `team-dev` |

### Execution

1. **Spawn parallel group**: All independent tasks in ONE message:
   ```
   Agent(subagent_type: "team-dev-front", prompt: "Implement task: ... [full context]")
   Agent(subagent_type: "team-dev-back", prompt: "Implement task: ... [full context]")
   ```
2. **Wait for completion**, collect results
3. **Spawn next group** (dependent tasks)
4. **Commit per group** (if `{branch_mode}`)
5. **Repeat** until all tasks complete

### Sizing
- 1-2 tasks → sequential
- 3-4 tasks → up to 3 parallel
- 5+ tasks → max 5 parallel, batched by dependency

---

## Output

```
✅ Implementation complete

Tasks: N/N done
Files changed:
- path/file.ts — [what changed]
Commits: N commits on {branch_name}
```

## Completion Condition
When this step is complete, immediately load and execute `step-05-validate.md`. Do not stop between this step and the next step.

## Next
Load `step-05-validate.md`
