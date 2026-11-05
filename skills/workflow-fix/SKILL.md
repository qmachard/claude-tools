---
# claude-tools: requires=reproduce-bug,verify-runtime,adversarial-review,reconcile-docs,ship
name: fix
argument-hint: "[-a] [-r] [-w] [-pr] <error description>"
description: Systematic bug fix — reproduce and find the root cause, choose a solution, implement it, prove it at runtime, then optional review and PR. Orchestrates the reproduce-bug, verify-runtime, adversarial-review, reconcile-docs and ship skills.
---

# Fix — Reproduce, Fix, Prove

An orchestrator: each stage is an atomic skill or a short gate. Run the stages in order, apply user feedback inside the current stage, never exit early.

> Tests passing ≠ fix working. The runtime check in `verify-runtime` is the proof.

## Policies

The shared rules in `.claude/rules/` apply — `language.md`, `concision.md`, `interactive-stops.md`. Specific to this skill:

- **Auto** — with `-a`, auto-select the recommended solution and skip confirmations. Doc changes still ask.
- **PR** — `-pr` is itself the authorization to commit, push and open the PR: no confirmation for those.
- **Scope** — fix the reported bug only; adjacent problems get reported.
- **Answers** — root cause, then fix, in a couple of lines. The investigation trail only if asked.

## Flags

Short flags or the same intent in plain words.

| Flag | Effect |
|---|---|
| `-a`, `--auto` | Recommended solution, minimal prompts |
| `-r`, `--review` | Adversarial review of the fix |
| `-w`, `--worktree` | Must run inside a git worktree; commit + push the fix for local review |
| `-pr`, `--pull-request` | Fix branch, commit, push and open a PR once verified |

## Stages

1. **Setup**
   - `-w`: if `git rev-parse --git-dir` equals `git rev-parse --git-common-dir`, stop — `-w` needs a worktree.
   - `-pr`: on `main`/`master`, `git checkout -b fix/<kebab-slug>` now, so the fix never lands on the default branch.

2. **Root cause** — `reproduce-bug` on the error. Keep its root-cause table and its tracked debug logs.

3. **Solutions** — research 2 to 3, without modifying files: a quick fix (symptom), a proper fix (root cause), and a refactor only when it prevents a whole class of bugs. For each: approach, files, effort, risk, pros/cons. Check them against the codebase's patterns and boundaries — through `team-architect` (`run_in_background: false`) when the fix crosses modules. Mark one as recommended, then let the user choose (`AskUserQuestion`; `-a` takes the recommended one).

4. **Fix** — implement exactly the chosen solution: read before writing, minimal changes, no "while I'm here". Trivial (1-2 lines) → directly; otherwise delegate to `team-dev-front` · `team-dev-back` · `team-dev` with the solution and the root cause. Then remove every tracked debug log — `grep -rn "\[DEBUG:" .` must be empty.

5. **Verify** — `verify-runtime`, exercising the original reproduction. The original error must be gone with no new one. A `skipped` runtime layer is not a pass: ask the user to run the reproduction. A failure → back to stage 3 or 4.

6. **Review** (`-r`) — `adversarial-review` (`--auto` with `-a`). Fix the Real CRITICAL/HIGH findings before going on.

7. **Confirm** — unless `-a`, ask the user to confirm the fix works (`AskUserQuestion`).

8. **Docs** — `reconcile-docs`, only when the root cause or the fix contradicts a documented contract, flow or requirement. Purely internal fix → skip silently.

9. **Ship** (`-w` / `-pr`) — `ship --kind fix --authorized`, level `pr` with `-pr`, `push` with `-w` only. Feed it the root cause, the chosen solution and the runtime check.

## Output

```
🔧 Fix verified
Root cause: <one line>
Fix: <one line> — <files>
Verification: ✓ static · ✓ checks · ✓ runtime [· ✓ review] · ✓ confirmed
[PR: <url>]
```
