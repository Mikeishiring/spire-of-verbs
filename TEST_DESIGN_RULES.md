# Spire of Verbs — Test Design Rules

## What the Test Is (TL;DR)
**You see `Your Input` → `AI + [ ? ]` → `AI Output` and prove you know which single word made the AI behave that way.**

In three lines:
- It tests **AI steering mastery**, not English dictionary trivia or reading stamina.
- Each floor groups **5–6 close-cousin words** people commonly confuse, exposing how AI actually pulls them in different directions.
- Reverse rounds build pattern recognition; the floor-end **Mastery Test** proves you can wield the right word live.

---

## The 6 Rules for Creating Any New Test

### 1. Pass the Same-Baseline Overlap Test First (Non-Negotiable)
Before finalizing any deck of words, run **every word in the deck on one single shared messy baseline** (visual + text) using only the bare prompt `"[Word] this."`
- If two outputs look/read nearly the same (e.g., `Restraint` overlapping `Minimalism` and `Deslop`), **cut the weaker word**.
- Never hide overlap by giving each word a different starting object.

### 2. Model-Honest Outputs Only (Never Dictionary Trivia)
- `AI Output` must be what a real model (Claude/GPT) would genuinely produce from `(Input + Word)`.
- Never stuff the textbook definition into the output, never invert the prompt direction (e.g., `Few-shot` announcing *"Matching 3 examples..."*), and **never invent facts** not present in `Input`.

### 3. One Synonym Neighborhood Per Floor (5–6 Cards Max)
- Group adjacent words from one shared intent:
  - **Level 1 ("Make it better"):** `Polish`, `Clean up`, `Tighten`, `Sharpen`, `Streamline`, `Harden`
  - **Level 2 ("Make it simpler / cleaner"):** `Clarity`, `Simplicity`, `Minimalism`, `TL;DR`, `Deslop`
  - **Level 3 ("Think sharper / guardrails"):** 16-card Researcher Deck dealt in calm 6-card hands
- **5 sharp cards beat 6 padded ones.** Never add a filler card just to hit a number.

### 4. Two-Second Scan Rule (Low Cognitive Load)
- Keep text cards to **~10–18 words** (one punchy sentence or 3–4 short steps).
- Open each floor with a **visual card** (or pair **Visual + Text** side by side for the same word) so the feeling lands instantly across mediums.
- Keep everyday variety (baking, coffee, cottages, travel, slides, checkout UI) and **never reuse the same visual anchor** (like the rough Cottage) for conflicting answers across levels.

### 5. Teach Through Real AI Misfires
- On any wrong guess, show **what AI would actually have done** with the card they picked on that exact input.
- End every floor with a **1-turn Live Mastery Test** (forward mode) where picking the wrong card produces an accurate, memorable AI misfire.

### 6. Two-Way Blind AI Check Before Shipping
1. **Blind Reverse Check:** Give a fresh model *only* `(Input, Output, card names)`. Target: **100% accuracy**. Any miss signals overlap or a weak prompt.
2. **Blind Forward Check:** Give a fresh model *only* `(Input, Word)`. Its natural output should match the direction of the card. If it consistently does something else, the test is misrepresenting what AI does with that word.
