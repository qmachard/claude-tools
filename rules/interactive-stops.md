# Interactive Stops

Every confirmation, clarification, or choice point — in a skill or a workflow — **MUST** go through the `AskUserQuestion` tool. Never as plain text expecting a reply, never as a "let me know" sentence, never as a presented summary followed by silence.

- `AskUserQuestion` forces a real stop and waits for the user, **even when permission mode is `bypassPermissions`**. A plain-text prompt does not stop in bypass mode — Claude silently continues.
- This covers every instruction that says "ask user", "present and ask", "wait for confirmation", "clarify ambiguities", "confirm with user", "choose between options", validation gates, branch/PR/commit/push confirmations, destructive operations, and edit/overwrite confirmations.
- A skill may define an auto mode (`-a`/`--auto`): in it, skip the question and apply the documented default. Guardrails marked **NEVER** (push, overwrite, auto-commit, silent doc changes) still ask, whatever the mode — unless the skill names an explicit exception.

Pushing to `main`/`master` is blocked mechanically by the `guard-push` hook, not by this rule. When it blocks a push, stop and tell the user; never look for a way around it.
