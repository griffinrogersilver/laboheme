# Status — v3.2.0 published; work continues on main (day 168), 2026-12-19

**Stopping point:** v3.1 is complete, tested on the target machine and merged to `main`.
It is ready but not published: publishing is the owner's call (see below). Nothing is half-done.

| Item | State |
|---|---|
| Game | v3.0 plus: eras 1929 and 1947; playable Picasso, Dalí, Beauvoir and Sartre; the café card game Le Jeu des Bohèmes; history during play. **2979/2979 tests passed** in Godot 4.8 on the target machine; smoke test clean (24 screens) |
| Where to start editing | **docs/ARCHITECTURE.md** (components and recipes), **CLAUDE.md** (how the work is run), **docs/HISTORY.md** (history cards and sources), `data/cards.json` (the card deck) |
| Testing | `tools/run_tests_background.sh tests` / `smoke` with the editor open, or CI on every push |
| GitHub | https://github.com/griffinrogersilver/laboheme: `checkpoints/day-04` … `day-108`, `release/v1.0.0` … `v3.0.0`, `backups` branch with bundles |
| Waiting on the owner | Nothing. v3.2.0 was published on day 159 (`release/v3.2.0`). |
| Since v3.1 (v3.2, on `main`) | Out of Paris: Argenteuil (1872, 1874), Giverny (1925, 1929), Montmartre (1874, 1887) and Auvers-sur-Oise (1872, 1874), each with its people and places; Montparnasse (1925, 1929, 1947, 1971), Les Halles, the Latin Quarter and the Marais (every era); flâneur memoirs for reading the streets; street furniture by era with historical captions (in Paris and the villages), glowing at night; the guest story Left Bank (1925); new lives: Paul Cézanne (1872), Toulouse-Lautrec, Suzanne Valadon, Erik Satie (1887), Colette and Josephine Baker (1925); a guest story in every era (After the Fire, The Hanging, The Iron Tower, Left Bank, Biguine, Contact Sheets, and the 1971 Poet on Sabbatical); the players' guide docs/FACT_AND_FICTION.md; 4713/4713 tests (CI); **since day 149:** later chapters for ten lives (Monet, Cézanne, Renoir, Verlaine, Valadon, Colette, Picasso, Beauvoir, Sartre), Montmartre in 1925, life threads by era, choices remembered in dialogue, chapters and threads; choices with lasting effects in every story and in later chapters; 4883/4883 tests (CI); **days 159–163:** fuller first stories for Verlaine, Renoir, Colette, Kiki, Baker, Rimbaud, Monet, Lautrec, Cézanne and Satie; 4957/4957 tests in Godot on the target machine and in CI; **days 164–168:** fuller stories for every life, painters rebalanced, clearer choices, draft notes for v3.3.0; 4972/4972 tests. Open questions: docs/QUESTIONS.md |
| v3.2 | Ready to publish whenever the owner wants: release notes in docs/release-notes-v3.2.0.md; `git push origin main:release/v3.2.0` (after v3.1.0, or instead of it) |
| Next | Depth, not more artists (owner, day 147): later chapters for lives in other eras, then choices with lasting consequences — see docs/LIFE_DEPTH.md; more lives; v3.2 release when the owner wants it |
