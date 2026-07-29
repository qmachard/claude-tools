# Step 00 — Initialize

## Rules
- Parse the user's prompt to determine type and subject
- Detect output target (local vs GitHub)

## Process

1. **Parse `$ARGUMENTS`**:
   - Extract flags: `-a`, `-e`
   - Remaining text = the prompt

2. **Clean prompt**:
   - Strip explicit prefix if present (`epic:`, `bug:`, `fix:`) → hint only, not final decision
   - Store cleaned prompt as `{subject}`

3. **Extract keywords** from `{subject}` for doc search

4. **Type detection happens in step-01** after gathering context — needs existing epics to decide

4. **Detect output target**:
   - If `.claude/project.json` exists with `github.owner` and `github.repo` → `{output_target}` = github
   - Else → `{output_target}` = local

5. **Discover existing structure**:
   - Epics index: `docs/epics.md` → get existing epic list and numbering
   - Stories folder: `docs/stories/` → get naming pattern and next number
   - If GitHub: use `gh-issue` agent to list existing epic/story issues

6. **Present** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📝 Create {Epic|Story|Bug}

   Subject: {subject}
   Output: {local file | GitHub issue}
   Existing epics: {N} found
   Existing stories: {N} found

   Searching docs for context...
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-01-context.md`. Do not stop between this step and the next step.

## Next
Load `step-01-context.md`
