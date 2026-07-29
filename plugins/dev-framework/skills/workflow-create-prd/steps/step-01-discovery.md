# Step 01 — Project Discovery

Discover and classify the project through collaborative conversation.

## Rules
- COLLABORATIVE dialogue, not command-response
- Classification only — NO content generation yet
- Load CSV data for intelligent classification

## Process

1. **Load classification data**:
   - Read `data/project-types.csv` — match project type signals
   - Read `data/domain-complexity.csv` — match domain signals

2. **Begin discovery conversation**:
   - If brief/docs exist: acknowledge and share understanding, then clarify
   - If greenfield: open-ended discovery
     - What problem does this solve?
     - Who's it for?
     - What excites you about building this?

3. **Listen for classification signals**:
   - **Project type**: web app, API, mobile, SaaS, CLI, etc.
   - **Domain**: healthcare, fintech, education, general, etc.
   - **Complexity**: low/medium/high (driven by domain)
   - **Context**: greenfield vs brownfield

4. **Confirm classification** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**:
   ```
   🔍 Project Classification

   Project Type: {type}
   Domain: {domain}
   Complexity: {level}
   Context: {greenfield|brownfield}

   Does this match your understanding?
   [C] Continue — [A] Adjust
   ```

5. **Save to frontmatter** when confirmed:
   ```yaml
   classification:
     projectType: {type}
     domain: {domain}
     complexity: {level}
     context: {greenfield|brownfield}
   ```

6. Update `stepsCompleted`

## Completion Condition
When this step is complete, immediately load and execute `step-02-vision.md`. Do not stop between this step and the next step.

## Next
Load `step-02-vision.md`
