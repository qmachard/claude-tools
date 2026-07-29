---
name: chat
description: Spawn a specialized agent and have an interactive conversation with it. Relays messages back and forth until the user exits.
argument-hint: '<persona> [initial message]'
---

# /chat — Conversation interactive avec un agent

Lance un agent spécialisé en tâche de fond et relaie les messages entre l'utilisateur et l'agent jusqu'à la fin de session.

## Personas disponibles

| Persona | Agent type | Rôle |
|---------|-----------|------|
| `architect` | `team-architect` | Design système, décisions techniques, architecture |
| `dev` | `team-dev` | Implémentation, debugging, code |
| `reviewer` | `code-reviewer` | Revue de code, qualité, sécurité |
| `pm` | `team-pm` | Produit, requirements, priorisation |
| `ux` | `team-ux` | Design UX, flows utilisateur, composants |
| `general` | `general-purpose` | Questions générales, recherche |
| tout autre mot | `general-purpose` | Persona libre avec description custom |

## Arguments

`$ARGUMENTS` — format : `<persona> [message initial optionnel]`

Exemples :
- `/chat architect How should I structure this API?`
- `/chat dev`
- `/chat legal What are GDPR implications for this feature?`

## Instructions

### 1. Parse les arguments

- Extraire le premier mot → **persona**
- Le reste → **message initial** (peut être vide)
- Dériver le **subagent_type** depuis la table ci-dessus (si inconnu → `general-purpose`)
- Construire le **nom de l'agent** : `chat-{persona}` (ex: `chat-architect`)

### 2. Spawn l'agent en background

Lancer l'agent avec `Agent` tool :
- `subagent_type` : dérivé ci-dessus
- `name` : `chat-{persona}`
- `run_in_background` : `true`
- `prompt` : voir template ci-dessous

**Template de prompt agent :**
```
You are acting as a conversational specialist in the role of: {persona}.

You are in an interactive chat session orchestrated by a relay agent. Each message you receive is from the user. Respond conversationally, concisely, and helpfully.

Rules:
- Stay in character as {persona}
- Answer the current message directly
- Do not repeat prior messages
- If the persona is a custom word (not a standard role), interpret it as a domain expert in that field
- When you receive "SESSION_END", respond with a brief farewell and stop

{if initial message exists}
First message from user: {initial message}
{else}
Introduce yourself briefly (1-2 sentences) and ask how you can help.
{endif}
```

### 3. Annoncer le début de session

Afficher à l'utilisateur :
```
Agent [{persona}] connecté.
Tape "exit" ou "quit" pour terminer la session.
---
```

Puis afficher la réponse initiale de l'agent dès qu'elle arrive.

### 4. Boucle de relais

Pour **chaque message de l'utilisateur** :

1. **Si le message est** `exit`, `quit`, `/quit`, `bye`, ou `fin` :
   - Envoyer `SESSION_END` à l'agent via `SendMessage` (`to: "chat-{persona}"`)
   - Afficher la réponse d'adieu de l'agent
   - Afficher `--- Session terminée.`
   - **Arrêter la boucle**

2. **Sinon** :
   - Relayer le message tel quel vers l'agent :
     ```
     SendMessage(to: "chat-{persona}", message: <message utilisateur>)
     ```
   - Attendre la réponse de l'agent
   - Afficher la réponse avec le préfixe : `[{persona}] `

### 5. Règles de relais

- **Ne jamais répondre à la place de l'agent** — uniquement relayer
- Afficher les réponses de l'agent telles quelles, sans reformulation
- Si l'agent met trop de temps, signaler : `[En attente de l'agent...]`
- Si l'agent produit une erreur, l'afficher et proposer de relancer

## Exemple de session

```
> /chat architect

Agent [architect] connecté.
Tape "exit" ou "quit" pour terminer la session.
---
[architect] Bonjour ! Je suis votre architecte logiciel. Comment puis-je vous aider aujourd'hui ?

> How should I split my monolith into microservices?

[architect] Great question. Start by identifying bounded contexts...

> exit

[architect] Good luck with your architecture! Feel free to come back anytime.
--- Session terminée.
```
