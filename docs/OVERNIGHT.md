# Overnight plan: 21 December 2026, about 04:00–12:00 Pacific

Set with the owner at 04:00 before they went to bed. Each overnight session reads this
file first, does the next unchecked item, ticks it, and saves (branch → develop → main,
PC sync, CI green). Notify the owner's phone **only for problems**.

## Owner's answers (04:00)

- Work, in this order: **deepen stories**, then **later chapters for Kiki and Dalí**, then
  **more life places**.
- **Creative decisions** in any of these kinds need **at least 3 alternatives** written up in
  docs/CREATIVE_CHOICES.md, with my favourite **built and playable** as the placeholder, and
  swappable: new invented characters; new game mechanics; story direction and endings; art and
  look. Everything else: decide and record as usual.
- **Dalí's later chapter era** is itself a creative decision (1971 at the Meurice, 1947, or other).
- **Publish v3.4.0 at the end of the night**, with placeholders noted in the release notes.
- PC on, Godot open: run tests and smoke screenshots there.
- In the morning, when the owner returns: **ask the questions in docs/CREATIVE_CHOICES.md
  first**, before anything else.

## Queue

- [x] Decisions in all eleven later chapters (days 197, 199)
- [x] Day 200: checkpoint 50 (run 1)
- [x] Deepen stories: a second decision in the first stories that have only one, starting with
      the shortest; keep 2–4 steps plus 1–2 choices per chapter
      - [x] Verlaine (Rimbaud's lodging), Renoir (the Bal), Colette (Rozven), Kerlan (creative #1) — run 1
      - [x] Guest stories 1872, 1874, 1887: Jeanne's petition, Jules's master, Théo's strike (creative #2–4) — run 2
      - [x] Guest stories 1925, 1929, 1947 (Ruth, Léon, Odile; creative #5–7) — run 3
      - [ ] Morrison's second decision (deferred: his story has 6 steps and 1 decision, within the guideline)
- [x] Kiki's later chapter (1947), creative decision #8 — run 3
- [x] Dalí's later chapter (1971, the Meurice), creative decision #9 — run 4
- [x] More life places, tied to lives and events (each new place's look is an art decision)
      - [x] Vallauris (Picasso 1947), Rozven (Colette 1925), Brest (Kerlan 1971, if she goes home); creative #11 — run 5
      - [x] Essoyes (Renoir 1887; creative #12); Pamplona and the Riviera opened to 1929 — run 6
      - Note (run 6): the bot's Dalí now takes ~35 days on the Goemans step: the exhibition jury
        rolls dice and meets every 14 days, so two refusals cost a month. Luck, not a game change
        (new actions shift the bot's random sequence). The bot now also only works where the life
        can get to (`test/bot-reachable`).
- [x] Day 203: progress report 199–203 — run 7
- [x] Release notes for v3.4.0 (docs/release-notes-v3.4.0.md) — run 7
- [x] Published `release/v3.4.0` at main 068a02e — run 8. CI tests and export passed; the GitHub
      release v3.4.0 is up with both Windows zips. Its description is GitHub's changelog link only
      (this session may not edit releases; v3.3.0 was the same); CI now attaches the notes file
      to future releases (`ci/release-notes`).
- [x] Morning: docs/STATUS.md refreshed; the 12 questions in docs/CREATIVE_CHOICES.md, to ask first

## Morning (12:30)

The owner answered all twelve: every built version kept, plus Jeanne's second decision (the
dead man's library) and a granite-cottage front for Rozven, both built on day 205.
