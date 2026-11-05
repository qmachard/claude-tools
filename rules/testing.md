# Testing

Never test in real conditions: no browser, no dev server, no `curl` against a running app, no real run of the feature to check it works. The user tests every change.

Verification stops at static checks and the project's automated checks (build, typecheck, lint, tests).
