# Step 01 — Load & Analyze Brief

Read the brief and extract what matters for writing the post.

## Rules
- Read the brief completely before extracting anything
- Infer structure from whatever format is provided
- If series context is available, use it to calibrate angle and tone

## Process

1. **Extract from brief**:
   - `{post_angle}` — the central argument or perspective of the post
   - `{arc_position}` — post N of M in the series (if mentioned)
   - `{key_points}` — 2–4 concrete ideas, examples, or facts to develop
   - `{credits}` — tools, methods, frameworks, or people to mention/attribute
   - `{hook_direction}` — any stated direction for the hook (counter-intuitive, provocative, etc.)

2. **Cross-reference with series context** (if `{series_content}` exists):

   Parse the series file for structured sections — extract if present:
   - `{series_arc}` — narrative arc / progression statement
   - `{series_sequence}` — ordered list of posts with their subjects and statuses
   - `{series_tone_rules}` — tone and style rules specific to this series
   - `{series_constraints}` — hard constraints (no offer, end with question, post count, etc.)
   - `{series_example}` — reference post example (use as calibration, not template)

   Then:
   - Confirm angle fits `{series_arc}` and the expected arc position — **MUST use `AskUserQuestion`**
   - Apply `{series_tone_rules}` on top of default tone rules
   - Note all active `{series_constraints}`
   - Use `{series_example}` to calibrate sentence length, rhythm, and level of abstraction

3. **Generate 3 hook candidates** — short opening lines that:
   - Could stop the scroll
   - Are counter-intuitive or create tension
   - Don't start with "Je" (LinkedIn best practice)
   - Stay true to the honest, non-hyped tone

4. **Present extraction** to user:
   ```
   📋 Brief analyzed

   Angle: {post_angle}
   Arc position: post {N} of {M}
   Key points:
   - {point 1}
   - {point 2}
   - {point 3}

   Tone rules applied: {series_tone_rules or "defaults"}
   Active constraints: {series_constraints or "defaults"}
   Credits to mention: {credits}

   Hook candidates:
   A) {hook A}
   B) {hook B}
   C) {hook C}
   ```

5. **Confirm** (unless `{auto_mode}`) — **MUST use `AskUserQuestion`**: Ask which hook direction to pursue, allow adjustments

## Completion Condition
When this step is complete, immediately load and execute `step-02-draft.md`. Do not stop between this step and the next step.

## Next
Load `step-02-draft.md`
