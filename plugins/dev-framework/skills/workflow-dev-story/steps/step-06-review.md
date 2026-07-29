# Step 06 — Review (Adversarial)

Independent code review of all changes. Security, logic, quality.

## Rules
- NEVER skip security review
- NEVER auto-approve without review
- Fix CRITICAL/HIGH findings before proceeding

## Process

### Normal Mode
Launch `code-reviewer` agents in parallel (Agent, subagent_type: `code-reviewer`):

1. **Security focus**: injection, auth, OWASP top 10
2. **Logic focus**: null handling, race conditions, edge cases
3. **Clean code focus**: naming, duplication, patterns

### Economy Mode (⚡)
Self-review checklist:
- [ ] No injection vulnerabilities
- [ ] All inputs validated
- [ ] Auth checks in place
- [ ] Error handling complete
- [ ] No hardcoded secrets

## Output

| # | Severity | Validity | File:Line | Finding |
|---|----------|----------|-----------|---------|
| 1 | CRITICAL/HIGH/MEDIUM/LOW | Real/Noise | path:L42 | Description |

## Resolution
- If Real findings with CRITICAL/HIGH severity: fix immediately
- Other Real findings: fix or document why skipped
- Noise: dismiss

## Completion Condition
When this step is complete, immediately load and execute `step-07-finish.md`. Do not stop between this step and the next step.

## Next
Load `step-07-finish.md`
