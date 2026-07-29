# Step 01 — Scan & Extract

Extract actionable instructions from all sources.

## Rules
- Extract INSTRUCTIONS, not documentation
- Every extraction must translate into a Claude Code directive
- Use `team-architect` for pattern extraction (unless `{economy_mode}`)
- Validate docs against actual codebase — reality wins

## Process

1. **Extract from architecture doc** (if exists):
   - **Tech stack**: Exact libraries and versions → "This project uses X"
   - **Naming conventions**: File, function, variable, DB naming → "Use camelCase for..."
   - **Patterns**: Component structure, service patterns, API patterns → "Follow this pattern..."
   - **Project structure**: Where files go → "Place components in..."
   - **Boundaries**: What belongs where → "Never import from X in Y"
   - **Decisions**: Key constraints → "Always use X for Y because..."

2. **Extract from PRD** (if exists):
   - **Domain rules**: Compliance, regulatory → "All user data must..."
   - **User types**: Who uses the system → "The system has N user roles: ..."
   - **Key constraints**: Business rules that affect code → "Payments must..."

3. **Extract from config files** (always):
   - **Scripts**: `npm run dev`, `npm run test`, `npm run build`, etc.
   - **Dependencies**: Key libraries that define how code is written
   - **Config**: TypeScript strictness, ESLint rules, test config
   - **CI**: What checks run on PR, required passing checks

4. **Extract from codebase** (validate and supplement):
   - **Actual file structure** (top 3 levels)
   - **Import patterns**: Absolute vs relative, path aliases
   - **Test patterns**: Where tests live, naming, utilities
   - **Error handling patterns**: How errors are handled consistently
   - **Environment**: `.env.example` variables, required env setup

5. **Cross-validate**: If docs say one thing but code does another, use code reality and flag the divergence

6. **Store extractions** as `{extractions}` organized by CLAUDE.md section

## Completion Condition
When this step is complete, immediately load and execute `step-02-generate.md`. Do not stop between this step and the next step.

## Next
Load `step-02-generate.md`
