---
name: idea
description: Capture a product idea as a GitHub issue labeled `idea` — no code, no branch. Checks it against the project's object model, then writes insight, current risk, recommendation, plan and expected impact into the issue body, ready for a later /epic. Use when the user drops a new idea, or asks to turn one into an issue or to enrich an existing `idea` issue.
argument-hint: "[<issue>] <idea>"
---

# Idea — a framed idea, parked in an issue

The output is **one GitHub issue** labeled `idea`, body from [`templates/idea.md`](templates/idea.md).
No branch, no repo edit, no agent: framing in depth is `/epic`'s job, which starts from this issue.

## Rules (CRITICAL)

- **No code, no repo edit.** Read docs and code freely to ground the idea; write only the issue.
- The issue is written in **French**, like everything the user reads; brand spelling per `CLAUDE.md`.
- **Concision**: every bullet either constrains the future epic or names a risk. No survey of options
  you would not pick.
- **Never invent a product decision.** A choice the user did not make is written as a _piste_.
- GitHub calls follow `rules/github.md`.

## Workflow

1. **Ground** — read the object-model doc if the project has one (vocabulary, invariants, admission
   rule), the PRD part the idea touches (via the PRD index), and grep the code it would change
   (tables, DTOs). Check for a duplicate:
   `gh api "repos/{owner}/{repo}/issues?labels=idea&state=open&per_page=100" --jq '.[] | "#\(.number) \(.title)"'`,
   and the `epic` label too.
2. **Frame** — fill the template:
   - 🎯 **Insight**: the real need, who pays for it, and where it hits the object model (or the
     missing concept).
   - ⚠️ **Risque**: the risks as things stand today — the tempting shortcut that breaks an invariant,
     feature creep, naming collisions with the documented vocabulary.
   - ✅ **Recommandation**: the model you would pick, with what is in and what is out.
   - 🛠 **Plan**: numbered, doc first when a concept is missing, then data (one migration), API,
     interfaces. Not a slicing — `/epic` slices.
   - 📈 **Impact attendu**: on monetization, differentiation or operations, in one short paragraph.
   - **Déjà fait** and **Référence** with absolute links to the default branch.
3. **Write** — an argument issue number → `PATCH` its body (keep the `idea` label); otherwise
   `POST repos/{owner}/{repo}/issues` with `labels[]=idea` (create the label if missing). The title
   states the result, no number. End the body with the GitHub footer.
4. **Report** — the issue link in one line, then the resume line in its own fenced block:

```
/epic <issue>
```
