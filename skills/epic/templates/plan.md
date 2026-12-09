# Plan de chantier — <titre de l'epic>

> 📋 **Plan de chantier de l'épic** — contrat commun à tous les agents qui l'implémentent, tenu à
> jour ici, dans l'issue, jamais dans le code. À lire **en entier** avant d'ouvrir une PR, avec
> `CLAUDE.md`<, [`<modèle objet>`](https://github.com/<owner>/<repo>/blob/<default>/<chemin>)><, les maquettes de
> [`docs/ux/<slug>/`](https://github.com/<owner>/<repo>/blob/<epic-branch>/docs/ux/<slug>/specs.md)>.
>
> Décision produit : <partie du PRD et FR concernées>.
>
> Pilotage : Levier **<Monétisation | Acquisition | Rétention | Ops/Automatisation | Dette>** ·
> Phase **<phase du PRD | Hors scope>** · Effort **<S | M | L>**.

## 1. Objectif

> <Le résultat en une phrase, du point de vue de l'utilisateur.>

<Ce qui existe aujourd'hui, ce qui change, pour qui. Un tableau écran ↔ code si un objet est renommé
ou créé.>

## 2. Invariants — à ne jamais casser

1. <Règle que toute étape doit respecter : lien déjà distribué, isolation des données, compatibilité…>

## 3. Vue d'ensemble

Tout le chantier vit sur la branche **`<epic-branch>`** : chaque étape part de cette branche et y
revient par sa propre PR. L'epic n'est fusionné dans `<default>` qu'à la fin, par la PR de recette, en
une seule mise en production.

**Avancement** — cocher une étape quand sa PR est fusionnée dans `<epic-branch>` :

- [ ] 1 · <résultat>
- [ ] 2 · <résultat>
- [ ] N · Recette de l'epic

```
1   <résultat>                       <migration | sans migration>
│
├── 2  <résultat>   ┐ en parallèle
└── 3  <résultat>   ┘
│
N   Recette de l'epic
```

### 3.1 Contrat de chaque PR

1. **Un résultat, une phrase.** Le titre dit ce qu'un utilisateur peut faire de nouveau, pas ce qui a
   été codé.
2. **Testable sur le seed en moins de cinq minutes.** `<commande de reset du seed>`, puis les étapes de la section
   « Comment tester » de la PR : adresses, clics, résultat attendu. Le seed est enrichi dans la même
   PR si le cas à tester n'y existe pas.
3. **Lisible.** Au plus ~1 000 lignes modifiées hors fichiers générés (schémas d'API,
   instantanés de migration, traductions). Au-delà, l'étape se coupe en deux PR qui restent chacune testables.
4. **Toutes les couches du résultat, testées** : modèles, API (routes + autorisations), écran (composants).
5. **La branche d'epic reste verte et utilisable** après chaque fusion : aucun écran à moitié fait,
   aucune entrée de menu vers une page vide.
6. **Au plus une migration**, et seulement pour les étapes qui en annoncent une.

## 4. Étapes

### 1 · <Résultat> — <migration | sans migration>

- **Ce que l'utilisateur peut faire** : <…>
- **Périmètre** : <modèles, API, écrans touchés — les noms, pas le code>
- **Comment tester** (seed) :
  1. <adresse / clic>
  2. <résultat attendu>
- **Terminé quand** : <critères vérifiables>

### Ordre et parallélisme

<Qui part après qui, ce qui peut tourner en même temps, les fichiers que deux étapes parallèles se
partagent.>

## 5. Recette de l'epic

Avant de fusionner `<epic-branch>` dans `<default>` : parcours complet de bout en bout sur le seed,
<cas de reprise des données de production si une migration transforme l'existant>, docs passées à
« construit ». Puis ouvrir la PR `<epic-branch>` → `<default>` (gabarit `templates/epic-pr.md` du skill `epic`),
qui porte `Closes #<issue>`.

## 6. Hors périmètre

- <Ce qui a été écarté, et pourquoi en une ligne.>
