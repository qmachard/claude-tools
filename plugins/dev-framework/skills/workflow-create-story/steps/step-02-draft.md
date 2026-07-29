# Step 02 — Draft Work Item

Generate the epic, story, or bug collaboratively with the user.

## Rules
- Use context gathered in step-01 to enrich the draft
- AC must be testable — given/when/then preferred
- Keep it concise — a story should fit on one screen
- WHAT not HOW — capabilities, not implementation details
- Collaborate: present draft, let user refine

## Templates

Use the template matching `{type}` from the `templates/` folder:
- `templates/epic.md` — Epic template
- `templates/story.md` — Story template
- `templates/bug.md` — Bug template

## Process

1. **Generate draft** using the appropriate template:
   - Fill from user prompt (`{subject}`)
   - Enrich with `{prd_context}` — add matched FRs, derive AC from journeys
   - Enrich with `{arch_context}` — add dev notes, patterns
   - Set numbering from `{epic_context}`

2. **Validate with `team-pm`** (unless `{economy_mode}`):
   - AC quality: are they testable?
   - FR coverage: does the story actually address the matched FRs?
   - Scope: is it **right-sized — small but not over-fragmented**? A story = one focused logical change (short, easily-reviewed PR — "1 PR = 1 logical change"). Split it if it mixes distinct concerns (e.g. session vs refresh vs RBAC); but keep steps of a single coherent change together (e.g. login + `/me` + logout = 1 story). Each story must stand alone as a reviewable PR, never a meaningless fragment.

3. **Present draft** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📋 Draft {Epic|Story|Bug}

   {full markdown content}

   [C] Continue to create — [E] Edit draft — [A] Adjust scope
   ```

4. **If user edits**: apply changes, re-present

5. Store final content as `{draft}`

## Completion Condition
When this step is complete, immediately load and execute `step-03-output.md`. Do not stop between this step and the next step.

## Next
Load `step-03-output.md`
