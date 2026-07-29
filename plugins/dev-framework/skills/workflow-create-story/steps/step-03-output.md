# Step 03 — Output & Finalize

Write the work item to its destination and update indexes.

## Rules
- Confirm before creating GitHub issues (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**
- Update epics index if it exists
- Never overwrite existing files without confirmation — **MUST use `AskUserQuestion`**

## Process

### Local Output (`{output_target}` = local)

1. **Determine file path**:
   - Epic: `docs/epics/epic-{N}-{kebab-title}.md`
   - Story: `docs/stories/story-{N.M}-{kebab-title}.md`
   - Bug: `docs/stories/bug-{kebab-title}.md`
   - Create directories if needed

2. **Write file** with `{draft}` content

3. **Update index** (if `docs/epics.md` exists):
   - If epic: add to epics list section
   - If story with parent epic: add to the epic's story table
   - If standalone story: note in a "Standalone Stories" section (create if missing)

### GitHub Output (`{output_target}` = github)

Use the `gh-issue` agent for all GitHub operations (create, update, label, link).

1. **Determine labels**:
   - Epic: `epic`, `backlog`
   - Story: `story`, `ready-for-dev`
   - Bug: `bug`

2. **Create or update issue** via `gh-issue` agent:
   - If an existing issue matches (same title or linked FR): **update** the issue body and labels
   - Otherwise: **create** a new issue
   - Title: `{type prefix} {title}` (e.g., "Epic: Notification System", "Story 2.3: Add CSV export")
   - Body: `{draft}` content
   - Labels: as determined
   - Prompt: `"Create issue titled '{title}' with labels {labels} in {owner}/{repo}. Body: {draft}"` or `"Update issue #{number} in {owner}/{repo}. New body: {draft}"`

3. **Link to parent** (if story with parent epic):
   - Add as sub-issue of epic issue via `gh-issue` agent
   - Prompt: `"Add issue #{child} as sub-issue of #{parent} in {owner}/{repo}"`

4. **Update local index** (if `docs/epics.md` exists):
   - Add GitHub issue link to the relevant section

### Summary

```
✅ {Epic|Story|Bug} created

Title: {title}
Type: {type}
Output: {file path or GitHub issue URL}
{if prd_context}PRD context: {N} FRs matched{/if}
{if epic}Suggested stories: {N}{/if}
{if story}Epic: {parent or Standalone}{/if}
{if github}Issue: #{number} — {url}{/if}
```

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
