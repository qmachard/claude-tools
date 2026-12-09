---
name: epic
description: Frame a new epic together — no code. Challenge the idea, optionally call the UX or architect agent, write the epic plan into the epic's GitHub issue, create the epic branch, slice it into testable feature steps, print one /apex prompt per step and offer to launch the next wave as sessions (one /apex session per step).
argument-hint: "[--ux] [--archi] [--prompts <issue>] [--session <issue>] <issue | epic idea>"
---

# Epic — frame, slice, hand off

Thinking partner first, writer second. The output is **a plan and prompts only**: the plan in the
**body of the epic's GitHub issue** (never a file in the repo — the code keeps only final docs), a
branch `epic-<issue>-<slug>`, and one `/apex` prompt per feature step. Each step is then built by a
separate agent — launched here as one session per step (phase 7) or by the user — in its own PR
**into the epic branch**; the epic merges into the default branch once, through the recette step's PR.

## No Code (CRITICAL)

Never edit anything outside the project's product and UX docs (PRD parts, the FR→epic map, a
`docs/ux/<slug>/` spec). No app code, no migration, no seed, no test, no dev server. Read code freely
to ground the plan. Repeat this rule to every agent you spawn. GitHub calls follow `rules/github.md`.

## Context

- Repository: !`git remote get-url origin 2>/dev/null`
- Default branch: !`git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##'`
- Existing epic branches: !`git ls-remote --heads origin 'epic-*' 2>/dev/null | sed 's#.*refs/heads/##'`

Project specifics come from `CLAUDE.md` (and the docs it indexes): the PRD and its phases, the
object-model doc and its admission rule, the seed/reset command, the doc checks, brand spelling, the
GitHub Project that tracks epics. A specific the project doesn't define is skipped, never invented.

## Flags

| Flag                | Effect                                                                |
| ------------------- | --------------------------------------------------------------------- |
| `--ux`              | Call `team-ux` in phase 2 without asking                              |
| `--archi`           | Call `team-architect` in phase 2 without asking                       |
| `--prompts <issue>` | Skip phases 1–5: re-read the plan from that issue's body, run phase 6 |
| `--session <issue>` | Skip phases 1–6: re-read the plan, launch the next wave in sessions (phase 7) — the flag is the authorization |

A bare issue number as argument (an `idea` issue from `/idea`) is the starting point of phase 1.
Without a flag, phase 2 still **offers** both agents.

## Workflow

### Phase 1 — Frame it together (loop)

1. Read only what the idea touches: the PRD index → the relevant parts, the object-model doc if the
   project has one (vocabulary, **admission rule**), the matching GitHub issue (label `idea` or `epic`),
   the relevant architecture parts, and the code it would change (grep, don't read whole apps).
2. Present a short **cadrage** in French:
   - 🎯 Le résultat en une phrase (what a user can do that they can't today) and who pays for it.
   - 🧩 Admission : where it fits the object model — or the missing concept to decide first.
   - ⚠️ Hypothèses fragiles, risques, ce qui existe déjà dans le code.
   - ✂️ Périmètre proposé + hors périmètre.
   - 📈 Pilotage — **Levier**: exactly one of `Monétisation` · `Acquisition` · `Rétention` ·
     `Ops/Automatisation` · `Dette` (none fits → say so plainly and challenge the epic); **Phase**:
     the PRD phase the epic belongs to, or `Hors scope` — only when the PRD defines phases.
3. Ask the open decisions with `AskUserQuestion` — always one question for **Levier** (and **Phase**
   when it applies), the recommended value first. Apply the answers, re-present only what changed,
   loop until the user validates the cadrage. Never invent a product decision the user didn't make.

### Phase 2 — Experts (optional)

Ask once (unless a flag already decided) with `AskUserQuestion` (multiSelect): `team-ux`,
`team-architect`, neither. Recommend UX when the epic adds or changes screens, architect when it adds
a table, an API resource, a permission or crosses a tenant/authorization boundary.

Spawn the chosen agents **in one message, in parallel, with `run_in_background: false`**. Prompt each
in English with: the validated cadrage, the docs to read (`CLAUDE.md`, the object-model doc, the UX
docs for UX, the architecture parts for archi), the No Code rule, the concision rule, and the
deliverable:

- `team-ux` — writes `docs/ux/<slug>/specs.md` (flows, screens, states, the pattern each screen
  reuses) and, only if a screen is genuinely new, static HTML mockups next to it. Returns the list of
  screens and open UX questions.
- `team-architect` — writes nothing; returns data model changes, migrations (how many, which step),
  API resources, permissions, isolation impact, invariants never to break, and the risks that force an
  order between steps.

Bring their open questions back to the user (`AskUserQuestion`) before slicing.

### Phase 3 — Slice into features

Vertical slices, never layers. Each step must satisfy the contract below; propose the slicing as a
dependency graph (ASCII) and validate it with `AskUserQuestion`.

**Contract of every feature step** (copied into the plan):

1. **Un résultat, une phrase** — the PR title says what a user can now do.
2. **Testable sur le seed en moins de cinq minutes** — the project's seed/reset command, then
   addresses, clicks, expected result. The step enriches the seed when the case is missing.
3. **Lisible** — ≤ ~1 000 changed lines outside generated files; above that, split into two
   testable steps.
4. **Toutes les couches** — models, API (routes + authorization), screen, tests.
5. **La branche d'epic reste verte et utilisable** after each merge — no half screen, no menu entry
   to an empty page.
6. **Au plus une migration**, and only in steps that announce one; two migration steps never run in
   parallel.

Derive the **Effort** from the slicing (recette excluded): `S` ≤ 2 steps, `M` 3–5, `L` ≥ 6 — an `L`
is a prompt to split the epic.

Mark which steps can run in parallel (they may only collide on additions to shared registries:
locale files, router, index files). End with a **recette** step: full journey on the epic branch
before it merges into the default branch.

### Phase 4 — Write the plan

1. An epic is identified by its GitHub issue number only — titles carry no number. Pick the branch
   name `epic-<issue>-<slug>` (create the issue first if none) and confirm it with `AskUserQuestion`.
2. Write the plan from [`templates/plan.md`](templates/plan.md) as the **body of the epic's issue**
   (`gh api -X PATCH repos/{owner}/{repo}/issues/<n> -F body=@<file>`, or `POST …/issues` to create
   it), with absolute links to repo files (`https://github.com/<owner>/<repo>/blob/<ref>/<path>`).
   Swap the `idea` label for `epic`; the title states the result, without a number. A body is capped
   at 65 000 characters. The plan's `Pilotage` line carries the validated Levier, Phase and Effort.
3. Product decisions taken in phase 1 that change scope go in the PRD part that owns them (edit the
   part, not the index); new requirements go in the project's FR→epic map if it keeps one.
   Architecture docs are **not** touched here — each feature PR reconciles them (apex `reconcile-docs`).
4. If `docs/` changed: run the project's formatter and doc checks on the touched files.

### Phase 5 — Epic branch

1. `git fetch origin <default>`, create the epic branch from `origin/<default>`. If the session
   imposes a development branch other than `epic-<issue>-<slug>`, ask with `AskUserQuestion` which
   one to push.
2. If phase 4 changed `docs/`, commit only those files (explicit paths, never `git add -A`):
   `📝 docs(prd): frame the <slug> epic`.
3. Push the branch. No epic PR yet: progress is ticked in the issue's step list, and the **recette**
   step opens the PR `epic-<issue>-<slug>` → default branch from
   [`templates/epic-pr.md`](templates/epic-pr.md), which closes the issue on merge.

### Phase 6 — Prompts

Phases 1–5 fill the context; the epic issue now holds everything phase 6 needs. Right after phase 5,
delegate phase 6 to a `general-purpose` agent (fresh context, no question asked): pass it the epic
branch, the issue number, the rules of this phase and the prompt template below; it reads the plan
from the issue body and returns the fenced blocks, which you print verbatim. Under `--prompts` the
session is already fresh — run this phase inline.

Print one fenced block per feature step, in launch order, grouped by wave
(`Vague 1 — en parallèle : 2, 3`). Each prompt is one apex call — `issue-brief` reads the plan, the
contract and the step from the issue, so the prompt carries only the pointers:

```
/apex -p --issue <issue> --step <N> --base <epic-branch> <résultat en une phrase>
```

The recette step uses the same call with `--step <N>` of the recette; its PR targets the default
branch (no `--base`) and follows [`templates/epic-pr.md`](templates/epic-pr.md).

Then, when `CLAUDE.md` names a GitHub Project for epics, one line from the plan's `Pilotage` line:
`Projet « <nom> » : Levier <…> · Phase <…> · Effort <…> · statut Todo.` (skipped under `--prompts`).
Then one line: each merged feature PR gets its box ticked in the issue's step list.

Then ask with `AskUserQuestion`: « Lancer la vague <W> (étapes <N>, <M>) en sessions, une par étape ? » —
`Oui, lancer maintenant (Recommandé)` → phase 7; `Non, je lance moi-même` → close. Close with the resume
lines, in their own fenced block — `/clear` is a user-only CLI command, so the skill can only print it:

```
/clear
/epic --session <issue>
```

(`/epic --prompts <issue>` reprints the prompts without launching anything.) Nothing else — no recap of the plan.

### Phase 7 — Sessions

One session per step of the **next launchable wave only** — later waves start from a branch that must
already hold the merged PRs of the previous one.

1. **Pick the wave** — from the issue's step list and the `Ordre et parallélisme` graph: the first wave
   whose steps are unticked and whose predecessors are all ticked. A predecessor still unticked → stop,
   name the open steps (their sessions are probably still running) and print the resume block. Only the
   recette left → one session for it.
2. **No duplicates** — `list_sessions` (`mine: true`): a non-archived session titled
   `epic #<issue> · étape <N>` is already running that step; skip it and say so.
3. **Launch** — in one message, one `mcp__claude-code-remote__create_session` per step (in the Claude
   desktop app, `mcp__ccd_session__start_session`; neither available → say so, print the prompts, stop):
   - `source_url`: the repo URL from `git remote get-url origin`; `source_revision`: the epic branch;
   - `title`: `epic #<issue> · étape <N> — <résultat>`; `tags`: `["epic-<issue>"]`;
   - `prompt`: that step's `/apex` prompt from phase 6, verbatim (under `--session`, build it inline
     from the phase 6 template);
   - never `permission_mode: "plan"` — nobody watches the approval prompt; model and effort inherited.
4. **Report** — one line per step: `Étape <N> — <résultat> → <session id>`, then one line: once the
   wave's PRs are merged and ticked, run the resume block.

## Entry Point

If `--prompts <issue>` is set: read the plan from the issue body, skip the steps already ticked in
its step list, go to phase 6. If `--session <issue>` is set: read the plan the same way, go straight to
phase 7. Otherwise run phases 1 → 6 in order, then phase 7 if the user accepts; user feedback is
applied inside the current phase. Never exit before phase 6.
