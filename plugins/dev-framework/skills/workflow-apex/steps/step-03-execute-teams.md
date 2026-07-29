# Step 03 — Execute (Teams)

Orchestrate team agents for parallel task execution. You are the team lead — NEVER implement code yourself.

## Rules
- NEVER write implementation code yourself — delegate to team agents
- Team was created in step-02-plan — DO NOT call TeamCreate again
- Use `bypassPermissions` mode for agent spawning
- Launch independent tasks in PARALLEL (single message, multiple Agent calls)
- Sequential for dependent tasks (wait for dependencies to complete)

## Team Agent Selection

Analyze each task and assign the right agent:

| Task Type | Agent | subagent_type |
|-----------|-------|---------------|
| Frontend (components, pages, CSS, hooks) | dev-front | `team-dev-front` |
| Backend (API, DB, services, auth) | dev-back | `team-dev-back` |
| Full-stack or ambiguous | dev | `team-dev` |

## Process

1. **Analyze tasks** for parallelism — group by dependency level
2. **Map tasks to agents** — choose the right specialist per task
3. **Spawn parallel group** — all independent tasks in ONE message:
   ```
   Agent(subagent_type: "team-dev-front", prompt: "Implement task: ... [full context]")
   Agent(subagent_type: "team-dev-back", prompt: "Implement task: ... [full context]")
   ```
4. **Wait for completion** — collect results
5. **Spawn next group** — tasks whose dependencies are now met
6. **Repeat** until all tasks complete
7. **Commit** (if `{branch_mode}` or `{worktree_mode}`): commit after each completed group, using explicit file paths (never `git add .` / `-A`)
8. **Push** (if `{worktree_mode}`): immediately after each commit, `git push -u origin {branch_name}` (first push) then `git push`. No confirmation needed — the user opted in via `-w` to enable local review.

### Team Sizing
- 1-2 tasks → sequential agents
- 3-4 tasks → up to 3 parallel agents
- 5+ tasks → max 5 parallel agents, batched by dependency level

### Agent Prompt Template
Each agent receives:
- Task objective and acceptance criteria
- File list (boundary)
- Relevant analysis context from step-01
- Plan excerpt for their specific task
- Instruction to report back with files changed + validation status

## Critical
- Team STAYS ALIVE through steps 04-08 — do NOT shutdown
- Shutdown happens ONLY in step-09-finish

## Completion Condition
When this step is complete, immediately load and execute `step-04-validate.md`. Do not stop between this step and the next step.

## Next
Load `step-04-validate.md`
