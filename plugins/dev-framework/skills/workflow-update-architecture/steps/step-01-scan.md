# Step 01 — Scan Codebase

Deep scan of the actual codebase to extract implemented architecture.

## Rules
- Scan REALITY, not what the doc says
- Use `team-architect` for thorough analysis (unless `{economy_mode}`)
- Be systematic — cover every category from the architecture doc

## Process

1. **Tech stack scan**:
   - Read `package.json` / `requirements.txt` / `go.mod` / `Cargo.toml` etc.
   - Extract actual dependencies and versions
   - Detect frameworks, ORMs, testing libs, linters, build tools
   - Check config files: `tsconfig.json`, `tailwind.config.*`, `next.config.*`, `.eslintrc`, etc.

2. **Structure scan**:
   - Map actual directory structure (top 3-4 levels)
   - Identify organization pattern (by feature, by type, hybrid)
   - Locate test directories and patterns
   - Find config file locations

3. **Pattern scan** — sample actual code:
   - **Naming**: Read 3-5 files per layer (components, services, API routes, DB schemas)
     - File naming convention
     - Function/variable naming
     - Database table/column naming (from schema files)
     - API endpoint naming (from route files)
   - **Structure**: How are components, services, tests organized?
   - **Formats**: API response shapes, error structures, date handling
   - **Communication**: Event patterns, state management, logging

4. **Decision scan**:
   - **Data**: What DB, ORM, migration tool, cache actually used?
   - **Auth**: What auth library/pattern actually implemented?
   - **API**: REST? GraphQL? tRPC? Mixed?
   - **Frontend**: What state management, component patterns?
   - **Infra**: CI/CD config files, Docker, deployment scripts

5. **Boundary scan**:
   - API routes and their organization
   - Service layer boundaries
   - Data access patterns
   - External integration points

6. **Store results** as `{actual_architecture}` for comparison

## Completion Condition
When this step is complete, immediately load and execute `step-02-compare.md`. Do not stop between this step and the next step.

## Next
Load `step-02-compare.md`
