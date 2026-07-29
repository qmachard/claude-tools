# Step 02 — Analyze

Explore the codebase to understand what exists and what needs to change. Pure context gathering.

## Rules
- ONLY gather information — no planning, no implementation
- Focus on files and patterns relevant to the story tasks
- Run `team-architect` and `team-ux` in parallel (single message, multiple Agent tool calls) when the story has UI scope — never serially.

## Process

### Normal Mode

1. **Detect UI scope** from `{story_content}`, `{tasks}`, and `{acceptance_criteria}`:
   - UI scope = true if the story mentions any of: screens, pages, components, views, forms, modals, layouts, design, styling, user flow, interactions, accessibility, responsive, frontend file paths (e.g. `*.tsx`, `*.vue`, `*.svelte`, `app/`, `pages/`, `components/`, `ui/`, `web/`).
   - Otherwise UI scope = false (pure backend / infra / tooling / docs stories).

2. **Run analysis agents in parallel** (single message with multiple Agent tool calls when UI scope = true):

   **Always** — `team-architect` (Agent, subagent_type: `team-architect`):
   - Explore project structure and conventions relevant to the story
   - Map dependencies around the areas that will change
   - Identify existing patterns to follow
   - Assess scope of impact
   - Confirm or correct the UI scope detection (the architect sees more of the codebase than the heuristic above)

   **If UI scope = true** — `team-ux` (Agent, subagent_type: `team-ux`) in parallel:
   - Identify user flows, screen specs, and interaction patterns implied by the story
   - Inventory existing components/design tokens to reuse and gaps where new components are needed
   - Flag accessibility, responsive, and state coverage concerns (loading / empty / error / success)
   - Reference existing UX docs/specs if present (e.g. `docs/ux/`, Figma links in the story)

3. **Merge outputs**: combine architect + UX findings into a single analysis. If the architect overrides the UI scope detection (e.g. flags hidden UI impact), spawn `team-ux` then before continuing.

### Economy Mode (⚡)
Direct exploration — no agents:
- `Glob` for project structure
- `Grep` for patterns related to story tasks
- `Read` key files that will be modified

## Output

**MANDATORY — do BOTH steps:**

**1. Display** analysis to user:
```
📊 Analysis complete

Related files:
- path/file.ts:L42 — [relevance to story]

Patterns to follow:
- [convention or pattern]

Dependencies:
- [what the story touches]

{if UI scope}
UX findings:
- User flow: [main flow]
- Components to reuse: [list]
- Components to create: [list]
- States to cover: [loading / empty / error / success]
- Accessibility / responsive notes: [if any]
{/if}
```

**2. Persist** — this is NOT optional, do NOT proceed to the next step until persistence is confirmed:
- **Local file** (`{story_source}` = "file"): Append/update an `## Analysis` section at the end of the story file
- **GitHub issue**: Do NOT comment on the issue — analysis will be included in the final recap

## Completion Condition
When this step is complete, immediately load and execute `step-03-plan.md`. Do not stop between this step and the next step.

## Next
Load `step-03-plan.md`
