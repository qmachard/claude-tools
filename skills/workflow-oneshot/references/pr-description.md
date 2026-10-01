# PR Description — French, plain-language

Every PR opened by a workflow (`/apex`, `/oneshot`, `/fix`) has its **title and body written in French**, for a developer who does not know this part of the codebase. The reviewer must understand *why* and *what* in under two minutes, without opening the diff.

> This file is duplicated in each workflow skill (skills install independently). `scripts/validate.sh` fails if the copies drift — edit them together.

## Writing rules

- **French, every accent** (é, è, ê, à, ç, ô, î, ï, ù, û). Code identifiers, file paths and commands stay as-is, in backticks.
- **Why before how** — open with the problem or need, in terms of behavior (what the user/system did before, what it does now), not in terms of files.
- **Plain language** — short sentences, active voice. Define any domain term, acronym or internal concept on first use (`le *slug* — l'identifiant lisible dans l'URL`). An analogy is welcome when the mechanism is abstract.
- **No diff paraphrase** — never list files one by one with "modifié X". Group by intent; mention a file only when the reviewer needs to look at it.
- **Honest** — say what was *not* done, what is risky, what was chosen over an alternative and why. No marketing ("améliore grandement", "robuste", "optimisé").
- **Short** — a section with nothing useful to say is omitted, not filled. Target: readable in under two minutes.

## Title

`<gitmoji> <phrase en français, verbe à l'infinitif>` — max ~70 characters, describes the effect, not the implementation.

- ✅ `🐛 Corriger le double envoi du formulaire d'inscription`
- ✅ `✨ Ajouter la validation de l'e-mail à l'inscription`
- ❌ `🐛 Fix handleSubmit in SignupForm.tsx`

## Body — feature / change (`/apex`, `/oneshot`)

```markdown
## Pourquoi
<Le besoin ou le problème, en 1-3 phrases. Ce qui se passait avant, ce qu'on veut maintenant.>

## Ce qui change
- <Changement visible ou comportemental, formulé simplement>
- <...>

## Comment ça marche
<Seulement si le mécanisme n'est pas évident : l'idée en quelques phrases, sans jargon non expliqué. Omettre sinon.>

## Comment vérifier
- [ ] <Étape concrète et reproductible : quoi lancer, où cliquer, quoi observer>
- [ ] <Checks automatiques passés : lint, typecheck, tests>

## Points d'attention
<Risques, choix discutables, limites connues, ce qui est volontairement hors scope. Omettre si rien.>
```

## Body — bug fix (`/fix`)

```markdown
## Le bug
<Ce que l'utilisateur ou le système observait, et dans quelles conditions. 1-3 phrases.>

## La cause
<Pourquoi ça arrivait, expliqué simplement — c'est la partie la plus utile pour le relecteur.>

## Le correctif
<Ce qui a été changé et pourquoi cette approche plutôt qu'une autre, en quelques phrases.>

## Comment vérifier
- [ ] <Reproduire le scénario d'origine : il ne doit plus échouer>
- [ ] <Checks automatiques passés : lint, typecheck, tests>

## Points d'attention
<Effets de bord possibles, cas non couverts. Omettre si rien.>
```

## Creating the PR

Pass the body through a quoted heredoc so accents, backticks and `$` survive untouched:

```bash
gh pr create --title "<titre en français>" --body "$(cat <<'BODY'
<corps en français>
BODY
)"
```
