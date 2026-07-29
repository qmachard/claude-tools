# Step 02 — Generate CLAUDE.md

Synthesize extractions into a clean, actionable CLAUDE.md.

## Rules
- CONCISE: Claude Code loads this every conversation — keep it dense
- ACTIONABLE: Every line is an instruction, not a description
- NO DUPLICATION: Don't repeat what's in docs — reference them
- If updating: PRESERVE user-added sections and manual customizations
- Target: 50-150 lines for most projects (never exceed 300)

## CLAUDE.md Structure

```markdown
# Project Name

Brief one-line description.

## Quick Start

Commands to build, run, test, lint. Copy-pasteable.

## Tech Stack

Key technologies and versions. Only what affects how to write code.

## Project Structure

Where things go. Key directories and their purpose.

## Conventions

Naming, patterns, imports, error handling. The rules for writing code here.

## Domain Rules

Compliance, business rules, constraints that affect implementation.

## Common Pitfalls

Things that break if done wrong. Learned from experience.
```

## Process

1. **If updating** (`{has_existing}` = true):
   - Parse existing CLAUDE.md sections
   - Identify **generated sections** (from docs) vs **manual sections** (user-added)
   - Manual sections: preserve as-is
   - Generated sections: update with new extractions
   - New sections from extractions: add at appropriate position

2. **Generate each section**:

   ### Quick Start
   - Extract from `package.json` scripts or equivalent
   - Format as executable commands:
     ```
     npm install          # Install dependencies
     npm run dev          # Start dev server
     npm run test         # Run tests
     npm run lint         # Lint code
     npm run build        # Production build
     ```

   ### Tech Stack
   - List only technologies that affect HOW to write code
   - Include versions only when they matter (breaking changes between versions)
   - Example: "Next.js 15 (App Router), TypeScript 5, Prisma 6, Tailwind 4"

   ### Project Structure
   - Show actual directory tree (top 2-3 levels)
   - Annotate purpose of each key directory
   - Example:
     ```
     src/
       app/          # Next.js App Router pages
       components/   # Shared UI components
       lib/          # Business logic and utilities
       server/       # Server-side code (API, DB)
     ```

   ### Conventions
   - File naming: "Components: PascalCase.tsx, utilities: camelCase.ts"
   - Imports: "Use @/ path alias for src/ imports"
   - Components: "Use function components with named exports"
   - Tests: "Co-locate tests as *.test.ts next to source"
   - Error handling: "Use Result pattern for business logic errors"
   - Only include conventions that are ESTABLISHED in the codebase

   ### Domain Rules
   - Only if domain has specific constraints (from PRD)
   - Format as directives: "All PII must be encrypted at rest"
   - Skip this section for general/low-complexity domains

   ### Common Pitfalls
   - Only include if known issues exist
   - Format: "Don't X — it causes Y. Instead, do Z."

3. **Present draft** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📝 CLAUDE.md {Created | Updated}

   Sections:
   - Quick Start: {N} commands
   - Tech Stack: {technologies}
   - Project Structure: {depth} levels
   - Conventions: {N} rules
   - Domain Rules: {included | skipped}
   - Pitfalls: {N} items / none

   {if update}
   Preserved: {N} manual sections
   Updated: {N} sections
   Added: {N} new sections
   {/if}

   [C] Continue — [A] Adjust — [P] Preview full file
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-03-validate.md`. Do not stop between this step and the next step.

## Next
Load `step-03-validate.md`
