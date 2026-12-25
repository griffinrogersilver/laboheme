# The ten design ideas (24 Dec 2026, days 240 on)

The owner asked for a design review with ten ideas, then: "Implement idea 1 through 10."
Before any of it was built the game was saved as `snapshot/day-239-before-the-ten-ideas`.

The hook they all serve: **you can't change history, only what it keeps.** What you make, in your own
hand, out of what is in front of you, either reaches 1971 or is lost.

| # | Idea | Branch | Main files | Day |
|---|---|---|---|---|
| 1 | Make the art yourself | `feature/making` | `systems/making.gd`, `systems/notebook.gd`, `art/view_composer.gd`, `art/canvas_painter.gd`, `art/sitters.gd`, `ui/making_screen.gd`, `data/making.json` | 240 |
| 2 | "What survives?" and a new antagonist | `feature/what-survives` | `systems/legacy.gd`, `data/legacy.json`, `data/plots/lost_hours.json` | 241 |
| 6 | Time answers back | `feature/what-survives` | `systems/traces.gd`, `systems/aging.gd`, `data/traces.json` | 241 |
| 3 | Hunger costs something | `balance/hunger` | `systems/pay_in_kind.gd`, `economy.gd`, `tools/balance_sim.py` | 242 |
| 7 | Your table at the café | `feature/your-table` | `systems/table.gd`, `world/table_layer.gd`, `data/table.json` | 243 |
| 9 | The Saturday verdict | `feature/saturday` | `systems/verdict.gd`, `ui/nail_screen.gd`, `ui/paper_screen.gd`, `data/verdict.json` | 244 |
| 10 | A demon that bargains, and lies | `feature/bargain` | `systems/bargain.gd`, `ui/bargain_screen.gd`, `data/bargain.json` | 245 |
| 5 | The 1971 exhibition | `feature/exhibition-1971` | `systems/exhibition_1971.gd`, `ui/exhibition_screen.gd`, `ui/exhibition_poster.gd` | 246 |
| 8 | The same night, the other chair | `feature/other-chair` | `systems/evenings.gd`, `ui/evening_screen.gd`, `art/evening_sets.gd`, `data/evenings.json` | 247 |
| 4 | The first ten minutes | `feature/first-ten-minutes` | `ui/prologue.gd`, `systems/first_steps.gd`, `data/prologue.json`, `data/first_steps.json` | 248 |

All ten are built. What it could have been instead: `docs/CREATIVE_CHOICES.md`, 16 to 22. What's true in it:
`docs/FACT_AND_FICTION.md`, "What you make, and what's kept".

## Rules for all ten

- No new artist and no new minigame. Making art is two or three choices inside the action that was
  already there.
- Only the player's own, invented work is at stake. The real record stays as it was.
- Every rule lives in a system with no UI in it, has a test, and has a default for when nobody is
  there to choose (`tests/playthrough.gd` plays every story without a screen).
- Pictures are drawn from the game's own scenes with general techniques of the time. No real picture is
  copied, and titles never repeat a real work's title.

## 1. Making: how it works

- **Where you stand is what you paint.** `view_composer.gd` turns the scene file into a picture at eye
  level: the ground in perspective, façades, props and people standing on it, the sky of that hour and
  that weather. 160 x 112.
- **A work remembers how it was made** (`how` in the work): place, hour, weather, manner, risk, the
  state you were in. The picture is stored small (`pic`, WebP in base64); words and tunes as text.
- **Risk:** smooth it for the Salon, your own manner, or risk everything. Safe work sells and is easily
  forgotten; bold work may fail now and last longer (idea 2 uses this).
- **Your state shows.** Fed and rested, the canvas is covered; hungry or worn out, bare canvas and mud.
- **Writers and singers** build from a notebook: lines overheard that day, things people said to them,
  the weather, the place, the hour. They pick three.

## 2. What survives

A work that leaves your hands is entered in `Game.legacy` with the way it went (`gallery`, `gift`, `supper`,
`burnt`…). Its luck was settled the day it was made. The odds come from the way, the quality, the risk, whether
somebody would miss it and what Saturday thought; you're told them in words. Some things of yours turn up
in other eras. The café's own story has a new antagonist, Madame Personne, who tidies away what nobody
asked for; "winning" is asking her name.

## 3. Hunger

Rents are 1.8 times what they were and rise with your rank. The café takes a picture for supper, and hangs it;
the concierge takes a good one against the rent. An eviction loses one work. See `docs/BALANCE.md`, days 242
and 248. Since day 249 those with nothing to hang can give her an evening's work instead, once in three weeks:
her letters, her niece's wedding, the stairs, the coal (`data/rent_by_hand.json`).

## 4. The first ten minutes

1971, a flea market, something in a frame that nobody can make out, and three things behind it: a bill for
paint, a blue page, a feather. Each is a life. The life learns the screen a piece at a time: first there's
one thing to do and an arrow; the needs, the money and the clock come after the first work; the stories come
after something to eat; the table at six. The first work turns out to be what was in the frame. "You can't
change history. Only what it keeps." It runs once on a device, or from "How it begins", and can be skipped.

## 5. The exhibition of 1971

Up to nine things that lasted and up to seven empty frames, on one wall you walk along. A label says how a thing
was made, whose hands it went through and who lends it. Friends come, and a goat. There's a visitors' book, a
card with the real life, and a poster to keep. Then back to the life, or end it there; a past life keeps its show.

## 6. Time answers back

Plant a tree outside the café, carve initials under a table, leave a letter in a bookstall, and look for them in
another year. One letter gets an answer.

## 7. Your table

Friends sit from six to eleven. They have an opinion about every one of the stories' 257 choices, and somebody
may stop coming. A full table is good for you, and speaks for you with juries and with history.

## 8. The other chair

Nine evenings covering all 21 lives, each from every chair at the table. What you choose in one is what the others
see in theirs. Each ends with what really happened, and what was invented.

## 9. Saturday

One nail, five voices, a hat, and a one-sheet paper on Sunday that names next week's judge: something to aim
at, or to refuse. What pleases a Saturday isn't always what lasts.

## 10. The bargain

At most every six days, late, at home: tonight's work for your sleep; burn that one; they said such things
about you. Each is a lie that daylight, the notebook or the friend can catch out. After three, you can show it the
list of your five best things and the weeks they came from.
