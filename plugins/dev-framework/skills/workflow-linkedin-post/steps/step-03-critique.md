# Step 03 — Critique

Adversarial self-review of the draft. Find what's weak and fix it.

## Rules
- Be genuinely critical, not validating
- Check every dimension below
- Only revise what actually fails the check
- Do not rewrite the entire post unless multiple issues are critical

## Critique Checklist

**Hook**
- [ ] Does it stop the scroll? Would a senior dev pause on this in their feed?
- [ ] Is it genuinely counter-intuitive — or just mildly interesting?
- [ ] Does it start with "Je"? → fix it

**Tone**
- [ ] Any hype words (incroyable, révolutionnaire, game-changer)? → remove
- [ ] Any false modesty ("j'ai fait une petite chose")? → remove
- [ ] Is the voice consistent first-person throughout?

**Substance**
- [ ] Are the claims specific? (name the tool, the method, the number)
- [ ] Any vague statements that a sceptical dev would dismiss? → make concrete
- [ ] Are credits accurate and present where needed?

**Structure**
- [ ] Are paragraphs too long? (max 3 lines each)
- [ ] Is the series bridge natural, not forced?
- [ ] Does the post work standalone — understood without reading the others?

**Closing question**
- [ ] Is the question genuinely open and curiosity-driven?
- [ ] Does it invite real experience sharing (not validation)?
- [ ] No hidden CTA or "DM me to learn more"?

## Process

1. **Run each check** against `{post_draft}`
2. **List findings**:
   ```
   🔍 Critique findings

   [PASS / FAIL] Hook — {comment}
   [PASS / FAIL] Tone — {comment}
   [PASS / FAIL] Substance — {comment}
   [PASS / FAIL] Structure — {comment}
   [PASS / FAIL] Closing — {comment}
   ```
3. **Apply fixes** for each FAIL — minimal, surgical edits
4. **Update** `{post_draft}` with revised version
5. If multiple critical failures → full redraft, then re-run critique once more

## Completion Condition
When this step is complete, immediately load and execute `step-04-output.md`. Do not stop between this step and the next step.

## Next
Load `step-04-output.md`
