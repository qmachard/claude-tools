# Execute — Orchestrated (`--teams`)

You orchestrate; the workflow's agents implement. No question can be asked once it runs — the last gate was the `plan-change` confirmation.

1. **Payload** — `args`: `{ levels: [[task, ...], ...], context: "<context excerpt from plan-change>" }`, each task with `id`, `title`, `objective`, `files`, `criteria`, `agent` (`team-dev-front` · `team-dev-back` · `team-dev`).
2. **Size** — 1-2 tasks: plain `Agent` calls instead. More: the script below, at most 5 implementers per level, within the session's workflow size guideline.
3. **Launch** it and wait for its completion before going on.
4. **Commit** — agents never touch git. Walk the results in dependency order: stage each task's files by explicit path (never `git add .` / `-A` / `git stash`), one gitmoji commit per task; with `-w`, push after each. Without `-w`, the push is left to `ship`.
5. **Sync** — mark completed tasks done; report any task the verdict flagged.

The barrier between levels is what enforces the dependency graph — keep it. Drop the verify stage for trivial tasks.

```js
export const meta = {
  name: 'dev-execute',
  description: 'Implement the planned tasks level by level, verifying each one as it lands',
  phases: [
    { title: 'Implement', detail: 'one agent per task, parallel within a dependency level' },
    { title: 'Verify', detail: 'file-boundary and acceptance-criteria check per task' },
  ],
}

const IMPL = {
  type: 'object',
  required: ['taskId', 'files', 'summary', 'status'],
  properties: {
    taskId: { type: 'string' },
    files: { type: 'array', items: { type: 'string' }, description: 'repo-relative paths actually written' },
    summary: { type: 'string' },
    status: { enum: ['done', 'partial', 'blocked'] },
    notes: { type: 'string', description: 'deviations from the plan, if any' },
  },
}

const VERDICT = {
  type: 'object',
  required: ['taskId', 'criteriaMet', 'boundaryRespected'],
  properties: {
    taskId: { type: 'string' },
    criteriaMet: { type: 'boolean' },
    boundaryRespected: { type: 'boolean', description: 'no file outside the task file list was touched' },
    gaps: { type: 'array', items: { type: 'string' } },
  },
}

const implPrompt = (t, context) => `Implement this planned task. Do NOT commit, stage, or stash anything — the orchestrator owns git.

## Task ${t.id}: ${t.title}
${t.objective}

## Files you may touch (hard boundary)
${t.files.join('\n')}

## Acceptance criteria
${t.criteria.join('\n')}

## Project context
${context}

Follow the existing conventions exactly. Add no feature that is not in the objective.`

const verifyPrompt = (t, impl) => `Verify planned task ${t.id} against its spec. Read the files on disk — do not trust the report.

Allowed files: ${t.files.join(', ')}
Reported files: ${(impl?.files || []).join(', ')}
Acceptance criteria:
${t.criteria.join('\n')}

Report whether every criterion is genuinely met and whether any file outside the allowed list was modified.`

const levels = args.levels
const results = []

for (let i = 0; i < levels.length; i++) {
  log(`Level ${i + 1}/${levels.length} — ${levels[i].length} task(s)`)
  const done = await pipeline(
    levels[i],
    t => agent(implPrompt(t, args.context), {
      label: `impl:${t.id}`, phase: 'Implement', agentType: t.agent, schema: IMPL,
    }),
    (impl, t) => agent(verifyPrompt(t, impl), {
      label: `verify:${t.id}`, phase: 'Verify', schema: VERDICT, effort: 'low',
    }).then(verdict => ({ taskId: t.id, files: impl?.files || [], impl, verdict })),
  )
  results.push(...done.filter(Boolean))
}

return results
```
