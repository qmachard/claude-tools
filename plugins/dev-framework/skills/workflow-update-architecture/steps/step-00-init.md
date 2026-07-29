# Step 00 — Initialize

## Rules
- Architecture document MUST exist — this is an update, not a create
- Parse the existing document to understand what was planned

## Process

1. **Parse input**: Extract architecture path and flags from `$ARGUMENTS`
   - Default path: `docs/architecture.md`

2. **Validate architecture doc exists**:
   - If not found → "No architecture document found. Use `/create-architecture` first."
   - Read the full document including frontmatter

3. **Parse document sections** — extract what's currently documented:
   - **Tech stack**: Libraries, frameworks, versions
   - **Decisions**: All architectural decisions by category
   - **Patterns**: Naming, structure, format, communication, process
   - **Structure**: Planned directory layout
   - **Boundaries**: API, component, data boundaries
   - Store as `{arch_content}` for comparison

4. **Show summary**:
   ```
   🔄 Update Architecture initialized

   Document: {arch_path}
   Sections found: {list}
   Last updated: {date from frontmatter}
   Flags: [active flags]

   Starting codebase scan...
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-01-scan.md`. Do not stop between this step and the next step.

## Next
Load `step-01-scan.md`
