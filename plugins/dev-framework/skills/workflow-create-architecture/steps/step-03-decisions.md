# Step 03 — Core Architectural Decisions

Facilitate collaborative decision making across 5 categories.

## Rules
- COLLABORATIVE — facilitate decisions, don't dictate
- Skip decisions already made by starter template or user preferences
- Verify technology versions via web search
- Use `team-architect` for technical feasibility (unless `{economy_mode}`)

## Decision Categories

### Category 1: Data Architecture
- Database choice (if not from starter)
- Data modeling approach (ORM, schema-first, etc.)
- Data validation strategy
- Migration approach
- Caching strategy

### Category 2: Authentication & Security
- Authentication method (OAuth, JWT, sessions, etc.)
- Authorization patterns (RBAC, ABAC, etc.)
- Security middleware
- API security (rate limiting, CORS, etc.)

### Category 3: API & Communication
- API design (REST, GraphQL, tRPC, etc.)
- Error handling standards
- API documentation approach
- Service communication patterns

### Category 4: Frontend Architecture (if applicable)
- State management
- Component architecture
- Routing strategy
- Performance/bundle optimization

### Category 5: Infrastructure & Deployment
- Hosting strategy
- CI/CD approach
- Environment configuration
- Monitoring and logging

## Process

For each category:

1. **Check what's already decided** (starter, preferences)
2. **Present remaining decisions** with options and trade-offs
3. **Get user input** — adapt explanation depth to user's expertise — **MUST use `AskUserQuestion`**
4. **Record decision** with version, rationale, and affected components
5. **Check cascading implications** → surface related decisions

After all categories:

6. **Validate with `team-architect`** (unless `{economy_mode}`):
   - Check all decisions are compatible
   - Verify no contradictions
   - Confirm versions are compatible

7. **Present summary** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🎯 Core Decisions Summary

   Data: {db} + {orm} + {cache}
   Auth: {method} + {authorization}
   API: {style} + {docs}
   Frontend: {state} + {components}
   Infra: {hosting} + {ci_cd}

   [C] Continue — [A] Adjust decisions
   ```

8. **Append to document**:
   ```markdown
   ## Core Architectural Decisions
   ### Data Architecture
   ### Authentication & Security
   ### API & Communication
   ### Frontend Architecture
   ### Infrastructure & Deployment
   ### Decision Impact Analysis
   ```

9. Update frontmatter: `stepsCompleted: [0, 1, 2, 3]`

## Completion Condition
When this step is complete, immediately load and execute `step-04-patterns.md`. Do not stop between this step and the next step.

## Next
Load `step-04-patterns.md`
