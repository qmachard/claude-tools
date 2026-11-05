# Adversarial Review — Workflow Script

For `--teams` only. Findings of each dimension are verified as soon as that dimension finishes.

`args`: `{ scope: "<diff range>", dimensions: [{ key, focus }, ...], agentType: "code-reviewer" }` — drop `agentType` when no `code-reviewer` agent is installed.

```js
export const meta = {
  name: 'apex-examine',
  description: 'Review the APEX diff across dimensions and adversarially verify each finding',
  phases: [
    { title: 'Review', detail: 'one reviewer per dimension' },
    { title: 'Verify', detail: 'refute each finding independently' },
  ],
}

const FINDINGS = {
  type: 'object',
  required: ['findings'],
  properties: {
    findings: {
      type: 'array',
      items: {
        type: 'object',
        required: ['severity', 'file', 'line', 'finding'],
        properties: {
          severity: { enum: ['CRITICAL', 'HIGH', 'MEDIUM', 'LOW'] },
          file: { type: 'string' },
          line: { type: 'integer' },
          finding: { type: 'string' },
          failureScenario: { type: 'string', description: 'concrete inputs/state -> wrong output' },
        },
      },
    },
  },
}

const VERDICT = {
  type: 'object',
  required: ['refuted', 'reason'],
  properties: {
    refuted: { type: 'boolean' },
    reason: { type: 'string' },
  },
}

const results = await pipeline(
  args.dimensions,
  d => agent(
    `Review this diff for ${d.focus}. Scope: ${args.scope}. Report only defects you can anchor to a file and line, each with a concrete failure scenario.`,
    { label: `review:${d.key}`, phase: 'Review', schema: FINDINGS, ...(args.agentType ? { agentType: args.agentType } : {}) },
  ),
  review => parallel((review?.findings || []).map(f => () =>
    agent(
      `Try to REFUTE this review finding by reading the code at ${f.file}:${f.line}. Claim: ${f.finding}. Scenario: ${f.failureScenario || 'n/a'}. Default to refuted=true if you cannot reproduce the failure.`,
      { label: `verify:${f.file}:${f.line}`, phase: 'Verify', schema: VERDICT, effort: 'high' },
    ).then(v => ({ ...f, validity: v?.refuted === false ? 'Real' : 'Noise', reason: v?.reason })),
  )),
)

return results.flat().filter(Boolean)
```

A finding a verifier could not refute is `Real`; the rest is `Noise`.
