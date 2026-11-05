# Output Language

Everything the user reads is written in **French**: summaries, plans, analyses, `AskUserQuestion` questions and options, reports, blocker messages, final recaps. Use correct French with every accent (é, è, ê, à, ç, ô, î, ï, ù, û).

Output blocks printed in skills and their `steps/*.md` are English templates — render them in French, keeping their structure, emoji, and variable names. Text quoted from elsewhere (review comments, logs, errors) stays in its original language.

Everything else stays in English: code, comments, identifiers, debug logs, file and branch names, commit messages, saved or generated files, and agent-to-agent prompts. Agents are instructed in English; their findings are reported back to the user in French.

**Exception — pull requests**: PR titles and bodies are written in **French, in plain language**, for a developer who doesn't know this part of the codebase. Open them through the `ship` skill, which carries the title format, body templates and writing rules.
