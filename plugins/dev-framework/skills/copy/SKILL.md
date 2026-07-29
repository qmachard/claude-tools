---
name: copy
description: Copy styled content (bold, italic, lists) to clipboard as rich text for pasting into emails, docs, etc.
---

# Copy to Clipboard (Rich Text)

Generate styled rich text from the user's request and copy it to the macOS clipboard. The user can then paste it into an email, Google Doc, Notion, etc. with formatting preserved.

## Input

The user provides either:
- A direct request: "copy this text: ..." or "/copy <content>"
- A reference to previous conversation content: "copy that", "copy the summary above"
- Instructions to generate content: "copy a thank-you email for..."

Arguments passed after `/copy` are the content or instruction.

## Workflow

1. **Identify content**: Determine what the user wants copied. If referencing prior conversation, extract the relevant content.

2. **Build HTML string**: Compose an HTML string (not a file) with:
   - Always start with `<meta charset="utf-8">`
   - Wrap content in `<div style="font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; font-size: 14px; line-height: 1.5;">`
   - Use semantic HTML tags for styling:
     - `<b>` / `<strong>` for bold
     - `<i>` / `<em>` for italic
     - `<ul>/<ol>` with `<li>` for lists
     - `<br>` for line breaks, `<p>` for paragraphs
     - `<h3>`, `<h4>` for section headers (avoid h1/h2 — too large for emails)
   - Content language should match the user's language (French by default)
   - Keep styling tasteful and professional — suitable for business emails

3. **Copy to clipboard** with a single `osascript` call (no temp files):
   ```bash
   osascript -e '
   use framework "AppKit"
   set htmlString to "<meta charset=\"utf-8\"><div style=\"...\">CONTENT HERE</div>"
   set htmlData to (current application'\''s NSString'\''s stringWithString:htmlString)'\''s dataUsingEncoding:(current application'\''s NSUTF8StringEncoding)
   set pb to current application'\''s NSPasteboard'\''s generalPasteboard()
   pb'\''s clearContents()
   pb'\''s setData:htmlData forType:"public.html"
   '
   ```
   For long content, write the HTML to `/tmp/claude_copy.html` first, then read it in osascript:
   ```bash
   osascript -e '
   use framework "AppKit"
   set htmlData to (current application'\''s NSData'\''s dataWithContentsOfFile:"/tmp/claude_copy.html")
   set pb to current application'\''s NSPasteboard'\''s generalPasteboard()
   pb'\''s clearContents()
   pb'\''s setData:htmlData forType:"public.html"
   ' && rm /tmp/claude_copy.html
   ```

4. **Confirm**: Tell the user the content has been copied, with a brief preview of what was copied.

## Rules

- NO INTERACTION: Generate and copy immediately, don't ask for confirmation
- CONTENT ONLY: Never include meta-text like "Here's the email:" — only the actual content to paste
- PROFESSIONAL STYLING: Keep it clean and suitable for professional communication
- PRESERVE INTENT: If the user says "copy the list above", copy exactly that content with appropriate formatting
- SMART FORMATTING: Apply bold/italic judiciously — key terms, headers, emphasis — don't over-style
