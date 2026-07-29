# Step 04 — Output

Deliver the final post.

## Process

1. **Display final post** in a clean block — ready to copy-paste into LinkedIn:

   ```
   ─────────────────────────────────────────
   POST FINAL — {arc_position}
   ─────────────────────────────────────────

   {post_draft}

   ─────────────────────────────────────────
   ```

2. **Character count** — display rough count (LinkedIn optimal: 1200–1500 chars for reach)

3. **Copy to clipboard** (if `{copy_mode}`):
   - Invoke the `/copy` skill with the post content
   - Confirm clipboard copy succeeded

4. **Series summary** (if series context was loaded):
   - If `{series_sequence}` was parsed, display the full post list with statuses — marking the current post as done
   - Suggest the subject and angle for the next post in the arc
   - If the series file is a local file (`{series_path}` is a real path), update the post's status from "À faire" to "Publié" in the table

5. **Done**:
   ```
   ✅ Post ready
   Arc: {arc_position}
   Length: ~{N} characters
   Clipboard: {copied / not copied}
   ```

## End of workflow

## Completion Condition
When this step is complete, stop the workflow and report the final outcome to the user.
