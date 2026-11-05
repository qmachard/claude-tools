# Interactive Stops

In a skill or a workflow, every confirmation, clarification or choice goes through `AskUserQuestion` — never a plain-text question. It is the only prompt that really stops, including in `bypassPermissions` mode, where a plain-text question lets Claude carry on alone.

In a skill's auto mode (`-a`), skip the question and take the documented default — except for gates the skill says always ask (doc changes, for one).

The `guard-push` hook blocks pushes to `main`/`master`. When it fires, stop and tell the user; never look for a way around it.
