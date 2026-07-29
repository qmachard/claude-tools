# Step 03 — Create Stories

Create implementable stories for each epic. Output as local files or GitHub issues.

## Rules
- Each story must be completable by a single developer
- Stories have clear acceptance criteria (given/when/then preferred)
- NO forward dependencies within an epic
- **Prefer small stories, but aim for the golden mean** — not over-fragmentation (see Story Sizing below)
- NEVER create a story without user approval (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**

## Story Sizing — small, but the golden mean

Bias toward **small stories** so implementation code stays highly readable: one story = one focused logical change → short PR, easy to review (aligns with the project rule "1 PR = 1 logical change"). But do **not** over-fragment — too many micro-stories hurts readability as much as stories that are too broad.

- **Split** a story that touches several *distinct* concerns (e.g. session vs refresh vs RBAC) into atomic units.
- **Group** steps that form a *single coherent change* into one story (e.g. login + `GET /me` + logout = 1 story; magic-link emit + consume = 1 story). Do NOT split `login` / `/me` / `logout` into three.
- **Litmus test**: each story must stand alone as a reviewable PR — never a fragment that makes no sense in isolation.
- **Calibration reference**: an auth epic lands at ~7 stories — not 5 too-broad, not 12 too-fine.
- Forward dependencies are fine as long as each slice is independently shippable in order.

## Story Structure

Each story includes:
- **Title**: Clear, action-oriented
- **Epic reference**: Parent epic
- **Description**: What and why
- **Acceptance Criteria**: Testable conditions (given/when/then)
- **Dev Notes**: Technical guidance, file references, patterns to follow
- **Dependencies**: Other stories this depends on (if any)

## Process

For each epic, in order:

1. **Design stories** — use `team-pm` agent (unless `{economy_mode}`):
   - Break epic into implementable stories — small but golden-mean: split distinct concerns into atomic units, group steps of a single coherent change (see Story Sizing)
   - Each story covers specific FRs or parts of FRs
   - Write acceptance criteria for each
   - Identify dependencies between stories

2. **Present stories for this epic** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📖 Epic N: {title}

   Story N.1: {title}
     AC: {count} criteria
     Deps: none
   Story N.2: {title}
     AC: {count} criteria
     Deps: Story N.1
   ...

   [C] Continue — [A] Adjust stories
   ```

3. **Create stories** based on `{output_target}`:

   ### Local Mode
   - Create `{stories_folder}/` directory if needed
   - Write each story as `story-{N}.{M}-{kebab-title}.md`
   - Story file contains full spec with references to architecture/UX docs

   ### GitHub Mode
   - Ensure labels exist: `epic`, `story`, `ready-for-dev`, `backlog`
   - Create epic parent issue (label: `epic`, `backlog`) if not already created
   - Create story issues (label: `story`, `ready-for-dev`) via `gh-issue` agent
   - Link story issues as sub-issues of epic issue via `gh-issue` agent
   - Story body contains full spec with AC checklist

4. **Update output file**:
   - Fill story tables in epic sections
   - Local: link to story files `[story-N.M-title.md](stories/story-N.M-title.md)`
   - GitHub: link to issues `[#N](https://github.com/{owner}/{repo}/issues/N)`

5. **Repeat** for all epics

6. **Generate sprint status file** (`{sprint_status_file}`):
   ```yaml
   project: {project_name}
   tracking_system: file-system  # or github-issues
   generated: {date}
   epics:
     - id: 1
       title: {title}
       status: backlog
       stories:
         - id: "1.1"
           title: {title}
           status: ready-for-dev
           file: stories/story-1.1-title.md  # or issue_number: 42
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-04-validate.md`. Do not stop between this step and the next step.

## Next
Load `step-04-validate.md`
