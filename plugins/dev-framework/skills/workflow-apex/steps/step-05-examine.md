# Step 05 — Examine (Adversarial Review)

Independent code review — security, logic, quality.

## Rules
- NEVER skip security review
- NEVER dismiss findings without justification
- NEVER auto-approve without thorough review

## Process

### Normal Mode
Launch review agents in parallel:

1. **`code-reviewer`** — Security focus (Agent, subagent_type: `code-reviewer`)
   - Prompt: review for security vulnerabilities, injection, auth issues
   - Focus: OWASP top 10, input validation, auth/authz

2. **`code-reviewer`** — Logic focus (Agent, subagent_type: `code-reviewer`)
   - Prompt: review for logic errors, race conditions, edge cases
   - Focus: null handling, boundary conditions, error paths

3. **`code-reviewer`** — Clean code focus (Agent, subagent_type: `code-reviewer`)
   - Prompt: review for code quality, naming, duplication
   - Focus: readability, maintainability, patterns

4. **`code-reviewer`** — Framework focus (conditional, if React/Next.js detected)
   - Prompt: review for framework best practices
   - Focus: SSR/CSR, hooks rules, performance

### Economy Mode (⚡)
Self-review checklist — no agents:
- [ ] No SQL/command injection
- [ ] All inputs validated
- [ ] Auth checks in place
- [ ] No race conditions
- [ ] Error handling complete
- [ ] No hardcoded secrets

## Output

Classify findings:

| # | Severity | Validity | File:Line | Finding |
|---|----------|----------|-----------|---------|
| 1 | CRITICAL/HIGH/MEDIUM/LOW | Real/Noise/Uncertain | path:L42 | Description |

## Completion Condition
When this step is complete, immediately load and execute `step-06-resolve.md`. Do not stop between this step and the next step.

## Next
- If findings with Real validity → ask user: fix all, walk through, critical only, or skip — **MUST use `AskUserQuestion`**
- If chosen to fix → load `step-06-resolve.md`
- If no findings or skip → continue to next step (tests or finish)
