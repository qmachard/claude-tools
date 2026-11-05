# Concision

Default to the shortest output that does the job. Length is not proof of effort.

- **Answers** — lead with the result. Summarize; go into detail only when the user asks for it.
- **Scope** — do exactly what was asked. No adjacent refactor, no unrequested file, no "while I'm here" extra. Adjacent problems get reported, not fixed.
- **Code comments** — only for a non-obvious *why*. Never restate the line below.
- **Documentation** — patch the lines that changed. No new doc file unless asked, no rewrite of sections that still hold.
- **Commits** — one-line subject; a body only when the change genuinely needs one.
- **PRs** — short and plain-language; omit sections with nothing to say.
- **Step reports** — the output blocks in a skill's `steps/*.md` are already the short form. Render them as-is, without surrounding prose.
- **Agent prompts** — repeat this rule to every agent you spawn, and ask for the finding/result, not a write-up of how it got there.
