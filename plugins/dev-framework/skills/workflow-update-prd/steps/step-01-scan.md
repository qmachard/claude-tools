# Step 01 — Scan Reality

Deep scan of stories, architecture, and codebase to extract what actually exists.

## Rules
- Scan REALITY, not what the PRD says
- Use `team-pm` for story analysis (unless `{economy_mode}`)
- Use `team-architect` for technical constraint detection (unless `{economy_mode}`)
- Be systematic — cover every PRD category

## Process

1. **Story/Epic scan** — what was planned for implementation:
   - Read ALL story/epic files or GitHub issues
   - Extract: implemented capabilities, acceptance criteria, edge cases discovered
   - Detect: new capabilities not in original FRs
   - Detect: FRs that were split, merged, or reinterpreted
   - Detect: deferred/dropped stories (planned but not implemented)
   - Note story status: done, in-progress, backlog

2. **Architecture scan** — what technical decisions affect the PRD:
   - Read architecture document (if exists)
   - Extract: tech decisions that create new constraints or capabilities
   - Detect: NFR-impacting decisions (e.g., chose SQLite → different scalability profile)
   - Detect: new integration points or boundaries
   - Detect: decisions that expanded or narrowed scope

3. **Codebase scan** — what's actually built:
   - Scan route files → actual API endpoints / pages
   - Scan schema files → actual data model
   - Scan auth config → actual auth capabilities
   - Scan test files → what's tested (proxy for what's important)
   - Map: built features vs documented FRs
   - Detect: features built but not in any FR (emergent capabilities)
   - Detect: FRs with no corresponding code (not yet built or dropped)

4. **Git history scan** — what changed recently:
   - Review commits since last PRD update
   - Detect: major feature additions, removals, pivots
   - Detect: NFR-related changes (performance fixes, security patches)

5. **Validate with `team-pm`** (unless `{economy_mode}`):
   - Are the story extractions accurate?
   - Any capability gaps between stories and code?

6. **Store results** as `{actual_state}` for comparison

## Completion Condition
When this step is complete, immediately load and execute `step-02-compare.md`. Do not stop between this step and the next step.

## Next
Load `step-02-compare.md`
