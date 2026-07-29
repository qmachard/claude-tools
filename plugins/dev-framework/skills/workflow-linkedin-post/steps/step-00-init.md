# Step 00 — Initialize

## Rules
- Parse ALL flags before any other action
- `copy_mode` defaults to `false`
- Brief can be a file path or inline text passed directly

## Process

1. **Parse input**: Extract brief reference and all flags from `$ARGUMENTS`

2. **Detect brief source**:
   - Argument contains `/` or `.md` → `{brief_path}` = file path, read it
   - Argument is inline text (no path markers) → `{brief_path}` = "inline", store as `{brief_content}`
   - No argument → ask user for brief — **MUST use `AskUserQuestion`**

3. **Detect series context**:
   - If `-s <file>` flag present → `{series_path}` = that file, read it
   - Else → look for `series.md` or `context.md` in same directory as brief file
   - If found → read and store as `{series_content}`
   - If not found → `{series_content}` = empty, continue without it

4. **Show summary**:
   ```
   ✍️  LinkedIn Post initialized
   Brief: {brief_path}
   Series: {series_path or "none"}
   Flags: [active flags]
   ```

## Completion Condition
When this step is complete, immediately load and execute `step-01-brief.md`. Do not stop between this step and the next step.

## Next
Load `step-01-brief.md`
