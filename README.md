# Spire of Verbs

A *Slay the Spire* & *Yu-Gi-Oh!*–inspired reverse-prompting deduction card game and 3-page visual guide showing why **"polish"** fails with AI — and what works instead.

* **Play Live:** https://mikeishiring.github.io/spire-of-verbs/
* **Jump straight to Level 2 (`Verb × Target` Fusion):** https://mikeishiring.github.io/spire-of-verbs/?mode=level2
* **3-Page Visual House Guide:** https://mikeishiring.github.io/spire-of-verbs/guide.html

---

## Why This Exists

Asking an AI to **"polish"** something is vague — models often over-decorate, add glossy marketing buzzwords, or change the identity of what you made. Narrower verbs (**Clean up**, **Tighten**, **Sharpen**, **Streamline**, **Harden**) — paired with an explicit **Target** and a **Guardrail** — steer AI with precision.

Instead of reading a blog post about it, you deduce the prompt **in reverse** from real Before → After transformations.

---

## How to Play

### Level 1 — Single Verb (Floor I)
* See a **Before → After** transformation (everyday sentences and visual house sketches).
* Play one of your 6 fanned 3D holographic **Verb Cards** (`Polish`, `Clean up`, `Tighten`, `Sharpen`, `Streamline`, `Harden`).
* **One-way process of elimination:** Each card can only be played once per floor, and answers stay hidden until the 6th card triggers the end-of-floor 3D flip reveal.

### Level 2 — `Verb × Target` Fusion (Floors II & III)
* Play **two cards** per encounter: first a gold-rimmed **Verb Card**, then a platinum-sapphire **Target Card** (`Proportions`, `Materials`, `Atmosphere`, `Voice`, `Steps`, `Guarantee`).
* Every 6-card hand uses all 6 Verbs once and all 6 Targets once, with rotated pairings between floors so you must read both *what moved* and *what changed*.

### Spire Systems & Controls
* **Hearts (`♥ 5/5`):** Misses cost hearts on floor resolution; strong floors (`5+/6`) heal `+1 ♥` at the campfire.
* **Relics (1 charge each per floor):**
  * **Oracle (`O`):** Highlights 2 candidate cards in your active hand (50/50 peek).
  * **Rewind (`Z`):** Undoes your last played card.
* **Keyboard shortcuts:** `1–6` plays a card, `O` uses Oracle, `Z` uses Rewind, `Enter` climbs to the next floor.
* **Seeded Challenge Links:** Click **Share** or **Share Result & Link** to copy a spoiler-free emoji scorecard and `?seed=...` URL so friends play your exact hand.

---

## Project Structure

Zero build step, zero backend — pure static HTML hosted directly on GitHub Pages:

```text
spire-of-verbs/
├── index.html   # Spire of Verbs game (Level 1 + Level 2 Fusion, 3D cards, canvas FX, Web Audio synth)
├── guide.html   # 3-page visual house explainer (Verbs -> Verb + Target -> Verb + Target + Guardrail)
├── README.md
└── LICENSE
```

## Local Development & Deploying Updates

Open `index.html` or `guide.html` directly in any browser (or serve locally with `python -m http.server`).

Any commit pushed to `main` automatically deploys to GitHub Pages at https://mikeishiring.github.io/spire-of-verbs/ within ~20 seconds.
