# Step 01 — Project Context Analysis

Analyze loaded documents to understand architectural scope and requirements.

## Rules
- Pure analysis — NO technology decisions yet
- Validate understanding with user before proceeding
- Use `team-pm` agent for requirements extraction (unless `{economy_mode}`)

## Process

1. **Extract requirements** from loaded documents:
   - **Functional Requirements (FRs)**: Numbered `FR1: description`
   - **Non-Functional Requirements (NFRs)**: Performance, security, compliance, scalability
   - **Technical constraints**: Existing systems, integrations, regulatory requirements
   - If epics exist: map epic structure to architectural components

2. **Assess project complexity** using `data/domain-complexity.csv`:
   - Match project domain signals
   - Determine complexity level (low/medium/high)
   - Identify domain-specific architectural concerns

3. **Identify cross-cutting concerns**:
   - Authentication/authorization patterns
   - Logging and monitoring needs
   - Error handling strategy requirements
   - Real-time features, offline capability, etc.

4. **Present analysis** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   📊 Project Context Analysis

   Requirements: {N} FRs, {N} NFRs
   Domain: {domain} — Complexity: {level}
   Key architectural aspects:
   - {aspect 1}
   - {aspect 2}
   Cross-cutting concerns: {list}

   Does this match your understanding?
   [C] Continue — [A] Adjust analysis
   ```

5. **Append to document** when confirmed:
   ```markdown
   ## Project Context Analysis
   ### Requirements Overview
   ### Scale & Complexity
   ### Technical Constraints
   ### Cross-Cutting Concerns
   ```

6. Update frontmatter: `stepsCompleted: [0, 1]`

## Completion Condition
When this step is complete, immediately load and execute `step-02-starter.md`. Do not stop between this step and the next step.

## Next
Load `step-02-starter.md`
