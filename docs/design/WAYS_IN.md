# Ten ways in (28 Dec 2026, day 250)

The owner played 0.4.0 on his phone and found four things: he couldn't get up from the café table; he felt "thrown
in there"; the status effects weren't clear; and the journal was too much at once. He asked for ten ways to make the
game more approachable, then: "Implement 1 through 10, just not 2. Not yet." Then for more room in the street, and
for a gift and a challenge for each life, from the real person.

What's underneath: the game has one loop (make something, let it go, see whether it lasted) and a new player used to
meet every system before going round it once. So most of this takes things off the screen; little of it explains.

| # | Idea | How it's built | Files |
|---|---|---|---|
| 1 | One new thing a day | The first week: make, eat, sleep; then selling, the table, people, the train, the nail, the clock. What's to come is there but shut, with its day on it, unless a story needs it. It opens by itself. | `systems/first_steps.gd`, `data/first_steps.json` (`steps`, `opens`) |
| 2 | See the ending first | **On this branch only.** As soon as you've made your first thing, 1971 shows you what becomes of it three ways (given to a friend, sold off a stall, under the bed), and then you choose. | `ui/ending_first.gd`, `data/ending_first.json`, `tests/suites/ending_first.gd`; one call in `main._check_first_steps` |
| 3 | A friend shows you | Somebody the person knew walks ahead of you on the first morning: they do it, you do it, next day you do it alone. | `systems/friend.gd`, `world/friend_walk.gd`, `data/how_to_live.json` |
| 4 | The first one's free | The first supper, the first late rent, the first Saturday on the nail. | `systems/how_hard.gd`, flags `free:*` |
| 5 | Three choices, then More | The best three for you just now, with the reason; the rest one press away. | `systems/useful.gd`, `ui/action_menu.gd` |
| 6 | Now, this week, this life | The journal's front page: now, by Monday, this life. The street shows only "now". | `ui/journal.gd`, `systems/goals.gd` |
| 7 | Point at a problem, get the way | X (or a finger on the bar) opens You at the worst need; "Show me the way" sends the gold arrow. | `systems/ways.gd`, `world/way_marker.gd` |
| 8 | Let the hurt do the teaching | A picture painted hungry hangs beside the one you'd have painted fed. You yawn, cough and sag before a bar turns. | `systems/making.gd` (`what_it_cost`), `ui/making_screen.gd`, `world/player.gd` |
| 9 | A page at bedtime | Made, changed, tomorrow. After two days away: "The story so far". | `systems/bedtime.gd`, `ui/night_page.gd` |
| 10 | A kind life, and how hard | Five lives marked as good first ones; Gentle, Honest or Hard, asked once and changed in Settings. | `systems/how_hard.gd`, `data/how_hard.json`, `ui/title_screen.gd` |

With them:

- **The opening pages** (`ui/life_card.gd`): who you are and what you want; your gift and challenge; how hard; how you
  live. Under 110 words a page, a test says so.
- **A gift and a challenge** (`systems/nature.gd`, `data/natures.json`): what each does, and the history behind it.
- **What a status means**, said once, the first time it happens, by the bars (`ui/hud.gd`, `tell`).
- **Room in the street** (`systems/whereabouts.gd`, `data/schedules.json`, `data/scenes/seine.json`): a pavement four
  deep and a road for the traffic; nineteen kinds of day instead of eight; whoever works in a shop is in the shop;
  never more than three outside a door, and the rest inside, in the place's own menu; and on a doorstep A is the door.

## Rules

- Nothing is ever locked by the first week that a story of yours needs (`Goals.wants`).
- A life from an older save is as it was: honest, whole menus of three-and-More, no first week, no free supper.
- Every number shown is the rules' own. `Useful` only orders; it never hides anything.
- The friend is somebody who could have been there. What they say is invented.
