# Spire of Verbs

A *Slay the Spire* & *Yu-Gi-Oh!*–inspired reverse-prompting deduction card game set inside the interactive 3D **Midnight Club**, paired with a live **Supabase Hall of Trophies** leaderboard and visual prompt guides.

* **Play Live (3D Midnight Club + Live Leaderboard):** https://mikeishiring.github.io/spire-of-verbs/
* **Jump straight to Level 2 (`Verb × Target` Fusion):** https://mikeishiring.github.io/spire-of-verbs/?mode=level2
* **Researcher & Lauren (`@poteto`) Deck Edition:** https://mikeishiring.github.io/spire-of-verbs/researcher.html
* **52-Word AI Prompt Dictionary:** https://mikeishiring.github.io/spire-of-verbs/dictionary.html
* **3-Page Visual House Guide:** https://mikeishiring.github.io/spire-of-verbs/guide.html

---

## Highlights

- **3D Midnight Club World**: Three interactive Spire floors (Basement + Boiler Room, Ground Floor, Top Floor Club), working elevator rides, tactile 3D dealt cards with physical wear, interactive desk instruments, and synthesized Web Audio foley.
- **Live Supabase Hall of Trophies (`L` or Leaderboard button)**:
  - **Three-Trophy Podium** (`2nd — 1st Center — 3rd`) crowning the Top 3 climbers with their uploaded PFP / Twitter avatar.
  - **Ranked PFP Roster** with thumbnails, accuracy stats, run counts, and clickable `#SEED` challenge buttons.
  - **Image & `@X` PFP Uploads**: Upload, drag-and-drop, or paste (`Ctrl+V`) an image (auto-cropped & compressed to WebP in Supabase Storage `spire-avatars`) or enter an `@X` handle.
  - **Returning-Player Persistence**: Remembers your identity, PFP, and personal best across page refreshes via `localStorage` + cookie + Supabase sync.

## Project Files

```text
spire-of-verbs/
├── index.html             # Unified 3D Midnight Club game + Supabase 3-Trophy Leaderboard
├── researcher.html        # Researcher Deck & Lauren (@poteto) edition
├── dictionary.html        # 52-word AI Prompt Dictionary
├── guide.html             # 3-page visual house guide
├── supabase/migrations/   # Postgres schema, RLS policies, leaderboard view & spire-avatars bucket
├── README.md
└── LICENSE
```
