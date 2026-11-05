---
name: review-feedback
description: Load the review comments of a pull request and apply the corrections — classify each comment, confirm, fix, test, commit. Use when the user asks to handle, address or apply PR review feedback.
argument-hint: "[PR number | owner/repo#N | PR URL]"
allowed-tools: Bash, Read, Edit, Write, Grep, Glob
---

# Review Feedback

## Context

- Current branch: !`git branch --show-current`
- Working tree: !`git status --short`
- Current PR: !`gh pr view --json number,title,state,url 2>/dev/null || echo "none"`

## Process

1. **Fetch** — the PR from the argument (number, `owner/repo#N`, URL), else the current branch's. Its details, review threads and CI status — through `gh`, or the GitHub MCP tools where `gh` isn't available. No PR found → stop and say so.
2. **Classify** each comment: **required** (directly applicable) · **discussion** (needs an answer before acting) · **suggestion** (nice-to-have).
3. **Present** — one line per comment, without restating the reviewer, then ask: apply · show only · need more info first.

   ```
   📋 PR #<n> "<title>" — <CI status>
   Required (<n>)
   - file.ts:42 → <change>
   Discussions (<n>)
   - <question>
   Suggestions (<n>)
   - <idea>
   ```

4. **Apply** — the required corrections, one by one, nothing around them. An ambiguous one → ask instead of picking an interpretation. Run the project's tests; a failure → show it and ask.
5. **Commit** — one commit whose message lists the comments addressed, one line each. The step-3 gate authorizes the commit; **never push** — that's the user's call.

## Output

```
✅ <n> corrections applied · tests ✓ · commit <sha> — ready to push
```
