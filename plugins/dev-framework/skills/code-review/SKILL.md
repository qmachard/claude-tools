---
name: code-review
description: Review code changes for security, logic, clean code, and best practices
---

# Code Review

Review current code changes for high-impact issues.

## Context

- Git available: !`git rev-parse --is-inside-work-tree 2>/dev/null || echo "no"`
- Current branch (if git): !`git branch --show-current 2>/dev/null || echo "n/a"`
- Changed files (if git): !`git diff --name-only HEAD~1 2>/dev/null || git diff --name-only --cached 2>/dev/null || git diff --name-only 2>/dev/null || echo "n/a"`

## Workflow

1. **Determine scope**:
   - If `$ARGUMENTS` contains a focus area (e.g., "security", "performance", "logic", "clean-code", "tests"), use it
   - If `$ARGUMENTS` contains file paths or a directory, limit review to those
   - Otherwise: review all changed files (git) or files passed by the caller, with `general` focus

2. **Gather files to review** (try in order, use first non-empty result):
   1. **Explicit paths**: file paths provided in `$ARGUMENTS` or by the calling agent — use directly, skip detection
   2. **Git detection** (only if inside a git work tree — check `git rev-parse --is-inside-work-tree`):
      - Unstaged: `git diff --name-only`
      - Staged: `git diff --cached --name-only`
      - Committed but not pushed: `git diff origin/HEAD...HEAD --name-only`
   3. **Non-git fallback** (no git repo, or git produced nothing):
      - If `$ARGUMENTS` contains a directory path, list reviewable source files in it (via `find` or `Glob`), excluding `node_modules`, `dist`, `build`, `.venv`, `__pycache__`, lockfiles, and binaries
      - Otherwise, ask the user to provide file paths or a directory to review, then exit if none provided
   - If no files found by any method, inform the user (explain that git is unavailable and no paths were given) and exit

3. **Read** all changed files completely

4. **Analyze** by focus area using the checklists below

5. **Report** findings using the output format below

## Focus Areas

### security
- Hardcoded credentials (`password.*=`, `api[_-]?key`, `secret.*=`)
- SQL injection (string concatenation in queries)
- XSS vulnerabilities (unescaped user input)
- Auth bypass (missing authorization checks)
- Dangerous functions (`eval`, `exec`, `system`)
- Input validation gaps

### feature-logic
- Business logic matches requirements
- Edge cases handled (null, empty, boundary)
- Error handling present and correct
- Race conditions in async code
- State management correctness
- API contract compliance

### clean-code
- Functions >50 lines (violate SRP)
- Nesting >3 levels (extract to functions)
- Code duplication >20 lines
- Long parameter lists (>3 params)
- Cognitive complexity >15
- SOLID violations

### tests
- Tests exist for new functionality
- Edge cases covered
- Error paths tested
- Mocks used appropriately
- Test isolation

### general
- Combine all focus areas
- Prioritize: Security > Logic > Clean Code > Tests

## Output Format

```markdown
## Review: {focus_area}

**Files reviewed**: {count}
**Issues found**: {count}

| Severity   | Issue         | Location     | Why It Matters | Fix          |
| ---------- | ------------- | ------------ | -------------- | ------------ |
| BLOCKING   | {description} | `file.ts:42` | {impact}       | {suggestion} |
| CRITICAL   | {description} | `file.ts:67` | {impact}       | {suggestion} |
| SUGGESTION | {description} | `file.ts:89` | {benefit}      | {suggestion} |

### Summary

{1-2 sentence summary of findings}
```

**Severity levels:**
- `BLOCKING`: Security vulnerabilities, logic bugs — must fix
- `CRITICAL`: Architecture problems, major code smells — strongly recommended
- `SUGGESTION`: Improvements that would help — optional

## Filtering Rules

**INCLUDE:**
- Security vulnerabilities (any)
- Logic errors
- Missing error handling for likely cases
- Code duplication >20 lines
- Functions >50 lines with multiple responsibilities
- Missing tests for critical paths

**EXCLUDE (nitpicks):**
- Formatting/whitespace
- Minor naming preferences
- "Could be cleaner" without specific issue
- Subjective style preferences
- Comments on unchanged code

## Rules

- NO auto-fixes — report findings only
- ALWAYS provide What + Why + Fix for each finding
- NEVER comment on code outside changed files
- If no issues found, say "No high-impact issues found"
