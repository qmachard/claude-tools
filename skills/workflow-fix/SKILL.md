---
# claude-tools: requires=reproduce-bug,verify-runtime,adversarial-review,reconcile-docs,ship
name: fix
argument-hint: "[-a] [-r] [-w] [-pr] <error description>"
description: Systematic bug fix — reproduce and find the root cause, choose a solution, implement it, prove it at runtime, then optional review and PR. Orchestrates the reproduce-bug, verify-runtime, adversarial-review, reconcile-docs and ship skills.
---

# Fix

Each stage is an atomic skill or a short gate. Run them in order to the end; user feedback is applied inside the current stage. Fix the reported bug only — adjacent problems get reported. The answer is the root cause, then the fix, in a couple of lines.

> Tests passing ≠ fix working. The runtime layer of `verify-runtime` is the proof.

| Flag | Effect |
|---|---|
| `-a`, `--auto` | Recommended solution, minimal prompts — doc changes still ask |
| `-r`, `--review` | Adversarial review of the fix |
| `-w`, `--worktree` | Must run inside a git worktree; commit + push the fix for local review |
| `-pr`, `--pull-request` | Fix branch, commit, push and PR once verified; the flag is the authorization |

## Stages

1. **Setup** — `-w`: if `git rev-parse --git-dir` equals `git rev-parse --git-common-dir`, stop: `-w` needs a worktree. `-pr`: on `main`/`master`, `git checkout -b fix/<kebab-slug>` now.
2. **Root cause** — `reproduce-bug`. Keep its table and its tracked debug logs.
3. **Solutions** — 2 to 3, without touching files: a quick fix (symptom), a proper fix (root cause), a refactor only when it prevents a whole class of bugs. Each with approach, files, effort, risk, pros/cons, checked against the codebase's patterns — by `team-architect` when the fix crosses modules. Recommend one; the user chooses (`-a` takes the recommendation).
4. **Fix** — exactly the chosen solution. 1-2 lines → directly; otherwise delegate to `team-dev-front` · `team-dev-back` · `team-dev` with the solution and the root cause. Then remove every tracked debug log.
5. **Verify** — `verify-runtime` on the original reproduction: the error gone, no new one. A `skipped` runtime layer is not a pass — ask the user to run the reproduction. Failure → back to stage 3 or 4.
6. **Review** (`-r`) — `adversarial-review` (`--auto` with `-a`); Real CRITICAL/HIGH findings are fixed before going on.
7. **Confirm** — unless `-a`, the user confirms the fix works.
8. **Docs** — `reconcile-docs`, only when the root cause or the fix contradicts a documented contract, flow or requirement.
9. **Ship** (`-w` / `-pr`) — `ship --kind fix --authorized`: `pr` with `-pr`, `push` with `-w`. It gets the root cause, the solution and the runtime check.

## Output

```
🔧 Fix verified
Root cause: <one line>
Fix: <one line> — <files>
Verification: ✓ static · ✓ checks · ✓ runtime [· ✓ review] · ✓ confirmed
[PR: <url>]
```
