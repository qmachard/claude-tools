# Step 01 — Load Story

Read the story spec and extract tasks, acceptance criteria, and context.

## Rules
- Read the ENTIRE story before extracting anything
- Infer structure from whatever format is provided — don't require a specific template
- If GitHub: use `gh-issue` agent to read the issue

## Process

### Local File
1. **Read** the story file completely
2. **Store** raw content in `{story_content}`
3. **Mark as in-progress**: Add `status: in-progress` at the top of the file (or update if a status line already exists)

### GitHub Issue
1. **Read issue** via `gh-issue` agent (Agent, subagent_type: `gh-issue`):
   - Prompt: "Read issue #{story_path} on {github_config.owner}/{github_config.repo}. Return the full issue body, title, labels, and all comments."
2. **Store** raw content in `{story_content}`
3. **Mark as in-progress** via `gh-issue` agent:
   - Remove `ready-for-dev` / `backlog` labels if present
   - Add `in-progress` label
   - Prompt: "On {owner}/{repo} issue #{story_path}: remove labels 'ready-for-dev' and 'backlog' if present, then add label 'in-progress'. Create the label if it doesn't exist."
### Extract Structure (both sources)

Infer from the content — adapt to whatever format is used:

1. **Tasks**: Look for:
   - Checkboxes: `- [ ] Task description`
   - Numbered lists under "Tasks", "Steps", "Implementation" headers
   - Sub-headers that describe work items
   - If none found: break the story into logical implementation tasks yourself

2. **Acceptance Criteria**: Look for:
   - Sections named "AC", "Acceptance Criteria", "Definition of Done", "Requirements"
   - Checkbox lists describing expected behavior
   - If none found: infer AC from task descriptions

3. **Context**: Everything else — dev notes, technical details, references, links

4. **Present extraction** to user:
   ```
   📋 Story loaded: {title}

   Tasks:
   1. [Task 1] — [brief]
   2. [Task 2] — [brief]

   Acceptance Criteria:
   - AC1: [description]
   - AC2: [description]

   Context: [summary of additional info]
   ```

5. **Confirm only if ambiguous** (skip silently otherwise; always skip in `{auto_mode}`):
   - Trigger `AskUserQuestion` ONLY when extraction is uncertain: zero tasks extracted, zero acceptance criteria, conflicting task lists in the source, or AC count obviously below the implied scope.
   - Otherwise display the extraction summary and proceed without prompting — the user can correct mid-workflow if needed.

## Completion Condition
When this step is complete, immediately load and execute `step-02-analyze.md`. Do not stop between this step and the next step.

## Next
Load `step-02-analyze.md`
