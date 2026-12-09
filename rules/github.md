# GitHub

- Call GitHub through `gh api` (REST): `repos/{owner}/{repo}/issues`, `…/pulls`, `…/comments`. Porcelain (`gh pr`, `gh issue`) and GraphQL are refused in cloud sessions; the GitHub MCP tools are the fallback where `gh` is missing.
- Owner and repo come from `git remote get-url origin`, never from memory. Write multi-line bodies to a file and pass `-F body=@<file>`.
- An issue is referenced as `#<n>` in PRs and commits; a PR into the default branch that resolves one carries `Closes #<n>`.
