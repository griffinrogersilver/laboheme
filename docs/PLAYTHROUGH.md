# Playthrough bot (day 174)

`tests/playthrough.gd` plays every life's stories the way a player would: story actions wherever
they're offered, talking to people, travelling through the clock, the career's ordinary work,
selling and entering shows, and the first option at every decision. It tops up needs each day
(survival is the balance simulator's job). It runs in `test_playthroughs` on every push; a
story that can't be finished fails the build. Each life's line is printed as `PLAYTHROUGH …`.

## What it found on day 174

- **A real crash:** Picasso started at home level 4 when the highest is 3, so every rent
  calculation in a Picasso game failed. Fixed; the validator now checks home levels.
- **Duplicated text:** Van Gogh's trade with père Tanguy told the story of the Tanguy portrait,
  which now has its own scene. Rewritten.
- **Slow goals:** Kiki's crowning (reputation 30) and Annie Kerlan's week at Bobino (reputation
  25) each took the bot a month. Lowered to 26 and 21. Baker's reputation 30 and 300 ₣ steps and
  Van Gogh's quality-45 painting are slow too but fit those lives; left as they are.
- **All 21 lives' stories, first and later chapters, can be finished.** Days the bot took
  (first story / later chapter): Rimbaud 9; Verlaine 8 / 9; Monet 32 / 33; Renoir 12 / 13;
  Van Gogh 68; Lautrec 1; Valadon 16 / 17; Cézanne 18 / 18; Satie 2 / 6; Stein 2;
  Hemingway 33; Fitzgerald 2; Colette 4 / 5; Baker 62; Picasso 33 / 40; Kiki 32; Dalí 33;
  Beauvoir 32 / 33; Sartre 3 / 4; Morrison 62; Kerlan 31.

The bot is quick where a story is mostly talking and story actions, so very short counts
(Lautrec, Stein, Fitzgerald, Satie) mean those stories need no grinding, not that they're short
to play: a player walks between places and looks after needs.

## Day 184: what the bot's numbers mean

Since day 184 the bot plays like a determined player: it chases reputation with the actions that
bring it, sells or works for money, trains a gated skill with the action that raises it most,
makes the kind of work a goal asks for, finishes a full draft before writing more, and stops as
soon as a step moves on. Every life now finishes with no slow steps and no dead ends.

It also does many actions a day without minding the clock, so its "days" are not a measure of
pacing: it proves every story can be finished. Pacing is the balance simulator's job
(`python3 tools/balance_sim.py <era> 30 10`), and the skill gates were set against it: a level or
two above where each life starts, where a focused player gains a level in roughly a week.
