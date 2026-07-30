---
name: review-feedback
description: Load PR review feedback and apply corrections immediately
allowed-tools: Bash, Read, Edit, Write, Grep, Glob
---

# Review Feedback

Charger tes retours de review et appliquer les corrections directement.

## Usage

Invoque ce skill sans argument pour la PR en cours, ou avec un numéro/URL :

```
/review-feedback                                    # PR en cours
/review-feedback 123                                # PR #123
/review-feedback owner/repo#123                     # PR externe
/review-feedback https://github.com/owner/repo/pull/123
```

## Workflow

### Phase 1 : Fetch

Récupère les détails de la PR et tes commentaires de review :
1. Determine PR : déduis de la branche en cours ou utilise l'argument passé
2. Fetch PR details : `gh pr view <PR>`
3. Fetch comments : `gh api repos/:owner/:repo/pulls/:number/comments`
4. Fetch review status : `gh pr status` pour voir l'état global

**Arrête si :**
- Pas de PR en cours ET aucun argument fourni
- La PR n'existe pas ou t'as pas d'accès

### Phase 2 : Analyze

Parse et synthétise tes retours :
1. Groupe les commentaires par fichier
2. Identifie les patterns :
   - Corrections requises (changements directement applicables)
   - Questions/discussions (retours qui demandent clarification)
   - Suggestions (nice-to-have, pas critique)
3. Vérifie les statuts CI/tests
4. Synthétise en structuré : JSON ou liste claire

### Phase 3 : Present

Affiche les retours de manière structurée :
```
📋 PR: #123 "Feature title"
👤 Reviewer: you
✅ Status: Ready for changes

## Corrections requises (3)
- file.ts:42 → Change X to Y (specifics)
- api.ts:18 → Add missing validation
- test.ts:8 → Update assertion

## Discussions (2)
- Should we handle edge case Z?

## Suggestions (1)
- Consider refactoring helper function
```

**Demande confirmation :**
- "Ready to apply these corrections?" → Continue à Phase 4
- "Just show me, don't change" → Stop
- "Need more info first" → Pause

### Phase 4 : Act

Applique les corrections line-by-line :
1. Pour chaque correction :
   - Localise le fichier et la ligne
   - Applique le changement
   - Vérifie la syntaxe (si possible)
   - **Commente la correction** : explique pourquoi la correction a été appliquée (dans un commentaire de code ou dans le message de commit)
2. Run tests si présents (npm/bun test)
3. Si tests échouent : affiche erreurs, demande guidance
4. Create commit avec message clair expliquant les changements appliqués

**Arrête si :**
- User dit "cancel"
- Trop de changements ambigus (demande clarification)
- Tests échouent après correction

### Final

- Montre le diff final
- Affiche le statut : "✅ Done — PR ready for push"

## Key Behaviors

- **Context-aware** : déduis la PR de la branche en cours par défaut
- **No guessing** : si un changement est ambigu, demande clarification
- **Test-driven** : run tests après chaque phase si présents
- **Reversible** : tous les changements sont en git, facile à annuler
- **Commented changes** : chaque correction est commentée pour expliquer pourquoi elle a été appliquée (contexte, justification, lien au feedback original)

## Example

```bash
$ /review-feedback
📋 PR #42 "Add user auth"
👤 Your comments (3)

Corrections requises:
1. src/auth.ts:15 → Add null check for user
2. src/api.ts:42 → Fix type error
3. tests/auth.test.ts:8 → Update mock

Ready to apply? (y/n) y
✅ Fixed src/auth.ts
✅ Fixed src/api.ts
✅ Fixed tests/auth.test.ts
✅ Tests passing
✅ Commit created: "Apply review feedback"
```
