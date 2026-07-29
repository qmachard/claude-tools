---
name: commit
description: Quick commit and push with minimal, clean messages
model: haiku
allowed-tools: Bash(git :*), Bash(npm :*), Bash(pnpm :*)
---

# Commit

Quick commit with conventional message format, then push.

## Context

- Git state: !`git status`
- Staged changes: !`git diff --cached --stat`
- Unstaged changes: !`git diff --stat`
- Recent commits: !`git log --oneline -5`
- Current branch: !`git branch --show-current`

## Workflow

1. **Analyze**: Review git status
   - Identify which files belong to the current task scope (files you modified/created in this session)
   - Nothing staged but in-scope unstaged changes exist: stage only in-scope files (`git add <file1> <file2> ...`)
   - Out-of-scope changes (files not touched in this session): leave unstaged, do NOT commit them
   - Nothing in scope to commit: inform user and exit
   - **Exception**: If user explicitly says "commit all", "commit everything", or names specific files, follow their instruction

2. **Generate commit message**:
   - Format: `<gitmoji> <Short description>` (under 72 chars, no body unless complex)
   - Use actual Unicode emoji, not `:shortcode:`
   - Examples: `✨ Add auth flow` · `🐛 Fix null pointer` · `♻️ Refactor DB pooling` · `✅ Add payment tests`

3. **Commit**: `git commit -m "message"`

4. **Push**: `git push`

## Rules

- SPEED OVER PERFECTION: Generate one good message and commit
- NO INTERACTION: Never ask questions - analyze and commit
- SCOPE-AWARE STAGING: Only stage files modified within the current task/session. Never use `git add .` or `git add -A` unless the user explicitly authorizes it
- NEVER STASH: Do not use `git stash` to set aside out-of-scope changes. Multiple agents may run in parallel and rely on the working tree — stashing can hide or lose their work. Leave out-of-scope changes untouched in the working tree
- RESPECT USER OVERRIDE: If the user specifies files or says "commit all", follow their instruction exactly
- AUTO-PUSH: Always push after committing
- IMPERATIVE MOOD: "add", "update", "fix" not past tense
