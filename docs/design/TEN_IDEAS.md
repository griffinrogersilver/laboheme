# The ten design ideas (24 Dec 2026, days 240 on)

The owner asked for a design review with ten ideas, then: "Implement idea 1 through 10."
Before any of it was built the game was saved as `snapshot/day-239-before-the-ten-ideas`.

The hook they all serve: **you can't change history, only what it keeps.** What you make, in your own
hand, out of what is in front of you, either reaches 1971 or is lost.

| # | Idea | Branch | Main files | State |
|---|---|---|---|---|
| 1 | Make the art yourself | `feature/making` | `systems/making.gd`, `systems/notebook.gd`, `art/view_composer.gd`, `art/canvas_painter.gd`, `art/sitters.gd`, `ui/making_screen.gd`, `data/making.json` | building |
| 2 | "What survives?" and a new antagonist | `feature/what-survives` | `systems/legacy.gd`, `data/legacy.json`, `data/plots/lost_hours.json` | |
| 6 | Time answers back | `feature/what-survives` | `systems/traces.gd`, `data/traces.json` | |
| 3 | Hunger costs something | `balance/hunger` | `systems/pay_in_kind.gd`, `economy.gd`, `tools/balance_sim.py` | |
| 7 | Your table at the café | `feature/your-table` | `systems/table.gd`, `data/table.json` | |
| 9 | The Saturday verdict | `feature/saturday` | `systems/verdict.gd`, `ui/paper_screen.gd`, `data/verdict.json` | |
| 10 | A demon that bargains, and lies | `feature/bargain` | `systems/bargain.gd`, `data/demons.json` | |
| 5 | The 1971 exhibition | `feature/exhibition-1971` | `ui/exhibition_screen.gd`, `systems/exhibition_1971.gd` | |
| 8 | The same night, the other chair | `feature/other-chair` | `systems/evenings.gd`, `ui/evening_screen.gd`, `data/evenings.json` | |
| 4 | The first ten minutes | `feature/first-ten-minutes` | `ui/prologue.gd`, `systems/first_steps.gd` | |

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
