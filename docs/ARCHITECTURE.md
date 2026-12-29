# Architecture: how Bohemian Paris fits together, and how to change it

The game is built from small parts that talk through a few narrow seams, so you can change
or replace one part without taking the others apart. This page is the map.

## The shape

```
data/*.json ──► Data (autoload) ──► systems (scripts/systems/*.gd, static, no UI)
                                          │  read/write
                                          ▼
                                     Game (autoload): all state of the current life
                                          │  emit
                                          ▼
                                     Events (autoload): signal bus
                                          │  listen
                                          ▼
                     UI (scripts/ui) and world (scripts/world): draw and take input
```

**Five rules keep it decoupled**
1. **Content is data.** Characters, careers, actions, places, people, stories, exhibitions,
   memoirs, tips and help text live in `data/`. Most changes never touch code.
2. **Systems never touch the UI.** They change `Game` and emit on `Events`; screens listen.
   A system can be tested without a single node on screen.
3. **UI never holds game state.** Screens read `Game` and call systems, so any screen can be
   rebuilt or replaced freely.
4. **One owner per concern.** Colours and panel styles are in `ui_kit.gd`, name tags in
   `name_tag.gd`, keys in `keybinds.gd`, saving in `save_load.gd`, the condition language in
   `plots.gd` (`cond_met`), actions added by other systems in `action_providers.gd`, the
   journal's Life-tab blocks in `journal_sections.gd`, notices in `toast_stack.gd`.
5. **Every rule has a test.** `tests/run_tests.gd` (engine), `tests/validate_data.py`
   (content), `tests/visual_smoke.gd` (screens).

## Component map

| Area | File | Owns | Uses |
|---|---|---|---|
| Content loading | `autoload/data.gd` | every `data/*.json`, lookups | — |
| State | `autoload/game.gd` | the current life: needs, money, skills, counters, flags…; input map; `check_progress()` | systems |
| Signals | `autoload/events.gd` | the signal bus | — |
| Art and sound | `autoload/pixel.gd`, `autoload/audio.gd` | generated sprites, tiles, music, sound effects | — |
| Time | `systems/time_system.gd` | clock, the **morning routine** (below) | many |
| Needs | `systems/needs_system.gd` | needs decay and consequences | weather |
| Money | `systems/economy.gd` | prices, demand, selling, rent, collections | relationships |
| Actions | `systems/careers.gd` | doing an action: costs, blockers, effects, ranks | action providers |
| Action providers | `systems/action_providers.gd` | registry of systems that add their own actions to places | exhibitions, commissions, apprentice |
| Stories | `systems/plots.gd` | quest steps, rewards, choices, **`cond_met`** (the shared condition language) | — |
| Milestones | `systems/memoirs.gd` | memoirs and the biography | plots, careers |
| Shows | `systems/exhibitions.gd`, `critics.gd` | juried shows, loans, opening stalls; reviews and critic favour | economy, relationships |
| People | `systems/relationships.gd`, `schedules.gd`, `commissions.gd`, `apprentice.gd` | romance and rivalry, routines, requests, students | economy |
| World state | `systems/weather.gd`, `random_events.gd`, `collection.gd`, `season_review.gd`, `calendar.gd` | weather, daily events, the collection market, season card, Upcoming | — |
| Player helpers | `systems/guide.gd`, `help.gd`, `keybinds.gd`, `lives.gd`, `leveling.gd` | tips, manual, bindings, past lives, XP curve | — |
| Real history | `systems/history.gd` | dated history cards from `data/history/` after plot steps, at story ends or on era days | plots |
| Scenes and trains | `world/scene_map.gd` (a scene from data), `systems/scene_travel.gd` (trains: an action provider), `Game.scene_id` (saved) | the Seine, Argenteuil, Giverny; who lives where; getting there | world, main |
| Café card game | `systems/card_game.gd` (rules, also an action provider and a journal section), `ui/card_table.gd` (the table), `ui/card_view.gd` (one drawn card) | Le Jeu des Bohèmes: deck, betting, bataille, the artists you've met | careers (for each card's lesson) |
| Gallery (day 206) | `systems/gallery.gd` (works from `data/gallery.json`, unlocks when a life's story ends, best scores in `user://gallery.json`), `gallery/art_level.gd` (base: intro card, clock, end card, Esc), `gallery/<id>.gd` (one short game per work) | post-game art levels on the title screen | plots (unlock), save_load |
| Street life (day 209) | `world/street_life.gd`, `data/street_life.json` | anonymous passers-by in each era's clothes, traffic on open roads (fiacres and omnibuses, taxis, Tractions, 2CVs), pigeons that scatter, dogs and cats; fewer people at night and in bad weather; looks only, nobody blocks or talks | world (paths, tiles) |
| Seasons on the ground (day 210) | `world/season_layer.gd` | leaves in autumn, snow on roofs all winter and drifts on the cobbles when it snows, blossom in spring; drawn above the façades, below people | world (buildings, tiles), Weather |
| Daily habits (day 210) | `systems/routines.gd`, `data/routines.json` | each life's real working routine at its places and hours: once a day, a card the first time, a second on day seven (+2 reputation) | Events.location_opened (one line in main.gd) |
| Café shift (day 210) | `systems/cafe_job.gd`, `minigames/cafe_shift.gd`, `data/cafe_job.json` | at every era's café: a light diner-dash shift for wages, tips and the staff meal; write at your table or talk with a regular to save | action provider; Events.minigame_requested, hosted in main.gd; the shift reuses the Gallery level frame (`keep_record = false`) |
| Inner demons (day 210) | `systems/demons.gd`, `minigames/demon_fight.gd`, `data/demons.json` | each life's demon comes after a story step and on bad nights (mood < 30, every 5 days at most); "Face it" at home opens a dodge-and-answer fight; winning lifts inspiration and energy, losing costs the night (never a life); the help page and the losing card give a real help line | day_started and the minigame host in main.gd; action provider; the validator bans harm words in whispers |
| Making (day 240) | `systems/making.gd` (what's made, how, what's risked, what it's worth), `systems/notebook.gd` (lines overheard), `systems/tunes.gd`, `art/view_composer.gd` (the scene as a picture), `art/canvas_painter.gd` (manners), `art/sitters.gd`, `ui/making_screen.gd`, `data/making.json` | two or three choices inside the actions that make things; a work keeps its `how`, `pic` and `text`; `plan_default()` chooses when nobody is there to | careers, economy (`create_work` takes a plan) |
| What survives (day 241) | `systems/legacy.gd`, `data/legacy.json`, `ui/find_card.gd`, `ui/work_picker.gd`; the café's story in `data/plots/lost_hours.json` | every work that leaves your hands (`Legacy.leave(work, way, opts)`) and what's become of it by any year (`alive_in`, `final`); things of yours that turn up in other eras | economy, gifts, pay_in_kind, exhibitions |
| Time answers back (day 241) | `systems/traces.gd`, `world/traces_layer.gd`, `systems/aging.gd`, `data/traces.json` | the tree, the initials, the letters; how a picture yellows | clock travel |
| Paying in kind (day 242) | `systems/pay_in_kind.gd` | supper and rent for a work (an action with `picks`, see `main._pay_in_kind`); rent for an evening's work (`data/rent_by_hand.json`, day 249) | legacy |
| Your table (day 243) | `systems/table.gd`, `world/table_layer.gd`, `ui/chairs_strip.gd`, `data/table.json` | five chairs from six to eleven; what each friend thinks of each of the 257 story choices (`on_choice`) | plots, verdict, bargain |
| The nail (day 244) | `systems/verdict.gd`, `ui/nail_screen.gd`, `ui/paper_screen.gd`, `data/verdict.json` | Saturday's five voices, Sunday's *Le Clou*, the 21 judges | table, making |
| The bargain (day 245) | `systems/bargain.gd`, `ui/bargain_screen.gd`, `data/bargain.json` | the demon's three lies and how each is caught out; a good stretch (up to 6 points of quality) | making, table, demons |
| The exhibition of 1971 (day 246) | `systems/exhibition_1971.gd`, `ui/exhibition_screen.gd`, `ui/exhibition_poster.gd`, `data/exhibition_1971.json` | what hangs, the labels, the visitors and their book, the poster (PNG); a past life keeps its own in lives.json | legacy, lives |
| The evenings (day 247) | `systems/evenings.gd`, `ui/evening_screen.gd`, `art/evening_sets.gd`, `data/evenings.json` | nine nights from every chair; your choices in `user://evenings.json` | plots (opens one when a life's story ends) |
| Said to your face (day 249) | `systems/to_you.gd`, `data/to_you.json` | what people say about a life, said to the person: `ToYou.said(line)`, `lines_of(npc, close)`, `quoted(line, who)`; the validator finds any line that names a life, or says he or she from somebody close, and has no second version | game.gd (talking), table |
| The first ten minutes (day 248) | `ui/prologue.gd`, `art/prologue_sets.gd`, `systems/first_steps.gd`, `world/way_marker.gd`, `data/prologue.json`, `data/first_steps.json` | the flea market; one thing to do at a time, and only what's needed on the screen (`FirstSteps.hides(what)`, `only(actions)`) | hud, action_menu, story_card, title |
| The ways in (day 250) | `systems/first_steps.gd` (the first week), `friend.gd` + `world/friend_walk.gd`, `how_hard.gd`, `useful.gd`, `ways.gd`, `bedtime.gd`, `live.gd`; `ui/life_card.gd`, `ui/night_page.gd`; `data/first_steps.json`, `how_to_live.json`, `how_hard.json` | learning by doing, one new thing a day; what a place offers first; the way to what's wrong (docs/design/WAYS_IN.md) | goals, how_you_are |
| A gift and a challenge (day 250) | `systems/nature.gd`, `data/natures.json` | one of each for every life, from the real person. Systems ask: `Nature.by("fall", {"need": "hunger"})`, `Nature.quality(kind, plan)`. A new kind of rule is a word in the data and one question where it matters | asked by needs, economy, careers, making |
| Goals and how you are (day 250) | `systems/goals.gd`, `systems/how_you_are.gd`, `data/how_you_are.json` | the story you follow, where its next thing is done, whether an action helps it (`wants`); the names and meanings of needs, moods and statuses, one name each everywhere | plots, needs |
| Who's where (day 250) | `systems/whereabouts.gd`, `systems/schedules.gd`, `data/schedules.json` | who's out on the pavement and who's gone in; `world.at_hand(p)` says what A does where you stand | goals |
| Things you walk behind (day 251) | `world/tall_layer.gd`, `Props.TALL`, `SceneMap.blocks(p)` | the world is y-sorted: people, trees, lamp posts and the café table are all at z 2, and whoever stands lower down the screen is in front. A new tall prop needs a line in `TALL` saying where its trunk is. `is_solid(tile)` is for finding a way; `blocks(point)` is for feet | the player, the scene |
| The clock's speed (day 251) | `systems/pace.gd`, `ui/pace_strip.gd` | the six speeds, and `Game.speed`; 0 is paused. What you do takes its own time at any of them | — |
| The journal (day 250) | `systems/journal_book.gd` (what it says), `ui/journal.gd` (the pages), `ui/ledger.gd` (a list, and the detail), `ui/paper_kit.gd` (the look) | three goals and five doors | everything it reports on |
| Saving | `systems/save_load.gd` | `FIELDS` (what is saved), three slots | Game |
| World | `world/world.gd`, `scene_map.gd`, `daylight.gd`, `night_lights.gd`, `fairy_lights.gd`, `npc.gd`, `player.gd`, `weather_fx.gd`, `name_tag.gd`; art in `art/facades.gd`, `art/props.gd` | the scene from `data/scenes/`, light over the day, people walking home, weather effects, labels | systems (read only) |
| Screens | `ui/*.gd` (`modal.gd` is the base for every overlay; `ui_kit.gd` the theme and widgets such as `scroll_text`) | HUD, menus, journal, cards, settings, title | systems (call) |
| Journal sections | `ui/journal_sections.gd` | registry of systems that add a block to the Life tab (`journal_section()`) | calendar, apprentice, commissions, exhibitions, careers |
| Notices | `ui/toast_stack.gd` | the toast stack (limit, timing, backing) | — |
| Tooling | `addons/test_trigger`, `tools/*.sh`, `tools/balance_sim.py` | background tests, checkpoints, balance | — |

**The morning routine** (`time_system._new_day`), in order: weather, upkeep (rent, stipends,
market), exhibition verdicts, commissions, apprentice, season review, collection market,
random event. A new daily system is one line here.

## How do I…

**…add a Gallery level?** Add an entry to `data/gallery.json` (`unlock_by` is the character
whose finished story opens it; `public_domain` false means an original, history-based level
that copies nothing from the work) and a script `scripts/gallery/<id>.gd` extending
`art_level.gd`: override `_setup`, `_step(delta, dir, act)`, `_progress` (0..1, the score),
`_done`, `_draw_level`, and `autopilot()` so the tests can play it. The test suite plays every
level with its autopilot and standing still; the smoke run screenshots each at 30%.

**…change a number** (prices, rent, XP, chances)? It's almost always in `data/` (careers, eras,
exhibitions, commissions, apprentices, critics, weather). Check the effect with
`python3 tools/balance_sim.py 1872 30 40`.

**…add a character?** Add an entry to `data/characters.json` (with a `coda` line if they're
historical), optionally a story in `data/plots/`, and list it in `data/manifest.json`.
`python3 tests/validate_data.py` tells you what's missing.

**…add an action at a place?** Add it to the career file (`data/careers/*.json`) or
`data/locations.json`. Use an existing `special`, or none, and it just works.

**…add a story step or choice?** Edit `data/plots/<story>.json`. Conditions use the shared
language: `counter`, `total`, `skill`, `rank`, `money`, `rep`, `rel`, `era`, `flag`, `days`,
`home`, `collection`, `need_below`, `any`, `all`.

**…change the café card game?** Everything you'd want to tune is in `data/cards.json`: the
artists on the face cards (name, years, a one-line bio, their pixel look), which career each
suit teaches, and the rules (ante, raises, the own-art bonus, how often the house folds). Swap
an artist by editing one entry; the validator checks that every suit has J, Q, K and A and
that the deck still teaches all six careers.

**…add a scene** (another village, a park, a quarter)? Write `data/scenes/<id>.json` like
`argenteuil.json`: the `map` and its `legend`, `slots` (places), `buildings`, `props`,
`garlands`, `exits`, `residents` (who lives there in which eras, where they stand, where they
sleep) and `reach` (the train from Paris: label, eras, fare, minutes). Add its places to
`data/locations.json` with their actions and list the scene in `data/manifest.json`. A country
scene needs a `country_station` slot for the train back. The validator checks all of it;
`scripts/systems/scene_travel.gd` offers the train automatically. NPCs who only live in a
scene get `"scene_only": true` so they don't also walk the streets of Paris.

**…add street detail with a caption?** Add a prop to the scene's `props`:
`{"kind", "x", "y", "variant", "eras", "solid", "note" or "notes": {era: text}}`. `eras` limits
when it's there; `solid: true` blocks its footprint in those eras only (the validator walks
every era to check nothing gets cut off); the caption shows in the box above the needs when
you stand beside it. New pictures go in `scripts/art/street_props.gd` (size in `SIZES`, one
painter function); `props.gd` hands it any kind it doesn't know. Or draw it as data, with no
code: a list of steps in `data/travel_props.json` (day 239; the steps are explained at the top of
`scripts/art/travel_props.gd`). `tests/travel_shots.tscn` photographs every travel place whole.

**…have a place exist only in some eras** (a café that opened in 1927)? Give the location
`"eras": [...]` in `data/locations.json`. Outside those eras it has no label and no door
(`Data.location_open`); give the building an era-limited twin without a door. A Paris
quarter is a scene like any other: `reach.from` is the Seine place you leave from (`station`
for the Métro, `quay` to walk), `return_at` the place you come back from.

**…send a story out of Paris?** A step's `actions` can be at any place in any scene
(`"location": "dome"`); give them `requires.eras` so they're greyed out in other eras. The
validator checks the place existed in those eras.

**…give a life its own pressures?** Add threads under the character's id in
`data/life_threads.json`: a `bond` (npc, start, drift, beats, strain), an `allowance` (amount,
every, needs_letter, letter_label) or a `debt` (start, interest, pressure, clear text).
`scripts/systems/life_threads.gd` runs them daily, offers the letter and debt actions at home
and shows them in the journal. See docs/LIFE_DEPTH.md.

**…add a history card?** One entry in `data/history/<life>.json` (see docs/HISTORY.md).

**…add a Saturday judge, an evening, or a friend's opinion?** One entry in `data/verdict.json`,
`data/evenings.json` or `data/table.json` (`plot:step:choice`). The validator says who's missing from a
chair, and which choice nobody has an opinion about.

**…read what a player is told?** `tests/month.tscn` lives twenty-eight days of six lives as an ordinary player
would, and writes every notice, card, paper and offer to `screenshots/month_<life>.txt` with its day and hour. It
checks nothing; it's for reading, and it's the quickest way to hear a line that comes round too often. When
something is said in turn, use `Game.next_of("key")`, which counts per life.

**…make something new follow a work out of the door?** Call `Legacy.leave(work, "<way>", {...})` and add the
way to `ways` in `data/legacy.json` with its `base` chance.

**…add a memoir, tip, exhibition or help section?** One entry in `data/memoirs.json`,
`guide.json`, `exhibitions.json` or `help.json`. The validator checks counters, eras, places
and placeholders.

**…restyle the game?** Colours and panel styles are in `scripts/ui/ui_kit.gd`, world labels
in `scripts/world/name_tag.gd`, and title-screen layout constants at the top of
`title_screen.gd`.

**…add a whole new system** (say, a newspaper you can write for)?
1. Write `scripts/systems/<name>.gd` with static functions only.
2. If it adds actions at places, give it `HANDLES`, `actions_at`, `blocker` and `perform`, and
   add it to `action_providers.gd` (one line).
3. If it runs every morning, add one line to `time_system._new_day`.
4. If it keeps state, add a `var` in `game.gd`, reset it in `reset_state()`, and add its name to
   `FIELDS` in `save_load.gd` (or to `RUNTIME_ONLY` if it must not be saved). A test fails if
   you forget either step.
5. If it should show in the journal's Life tab, give it `journal_section()` and list it in
   `journal_sections.gd`.
6. Add a file to `tests/suites` with a `func run(t: Node)` that calls `t.check(cond, "what it means")`.
   It's found by itself, and `tests/quick_runner.tscn` runs only these files, in under a minute.
   (An older `test_<name>()` in `tests/run_tests.gd` has to be named in `TESTS`; the validator checks.)

**…remove a system?** Undo those same lines; nothing else refers to it.

### …gate a story on a skill (day 182)

- A step: add `{"type": "skill", "skill": "prose", "level": 5, "label": "Prose level 5"}` to its
  conditions and say so in the objective ("You'll need Prose 5."). The journal adds "(you: 4)".
- A decision: add an option with `"requires": {"charm": 4}`. The story card shows it locked with
  what's missing ("🔒 … [needs Charm 4 (you: 2)]") until you have it; `Plots.choose` refuses it.
  Every decision must keep one option anyone can take (the validator checks), and the label must
  not carry its own `[...]` tag: the game adds it.
- A decision can also open with friendship: `"requires": {"rel:zola": 40}` (day 187); the lock
  reads "Friendship with Émile Zola 40 (you: 12)".
- `scripts/systems/skill_gates.gd` answers the questions (met, missing, story_needs) and changes
  nothing. The playthrough bot trains a gated skill with the best action that raises it.

## Testing and safety nets

**Every story can be finished.** `tests/validate_data.py` follows each step's conditions and
checks that what they count exists (an action, a custom story counter, a show), and that the
people and places they need are there in that life's era — in Paris, or in a scene you can
reach then. A typo, or a person from the wrong era, fails the check with the step named.


| Check | Command | Needs |
|---|---|---|
| Content | `python3 tests/validate_data.py` | Python only |
| Engine tests | `bash tools/run_tests_background.sh tests` | the Godot editor open with the project (Test trigger plugin enabled) |
| Every screen | `bash tools/run_tests_background.sh smoke` (screenshots in `screenshots/`) | same |
| Balance | `python3 tools/balance_sim.py <era> <days> <lives>` | Python only |
| Restore any checkpoint | `bash tools/recreate_checkpoints.sh <bundle> <dir>` | git |

Tests never touch a player's files: they redirect `SaveLoad.prefix` and `Lives.path`.

**Older saves (day 249).** `tests/saves/<version>/` holds saves that version wrote itself, 27 lives from 1 to 164
days in. `tests/suites/old_saves.gd` opens each, checks that nothing is lost, puts its works through everything
that has been added since, and plays a fortnight. When data or fields change meaning, put the change for older
saves in `SaveLoad._rename` or beside it (`_number_titles`), never in the systems. To add a version: run
`tests/make_saves.tscn` in the commit that was handed out. `"save:0.3.0/monet"` in `tests/month.gd` reads out
the month after the update.


### Recipe: later chapters and lasting choices (days 149–152)

- **Later chapter:** a plot with `"character"`, `"after": "<first story id>"` and its own `"era"`.
  `Plots._shows_now` hides it until the first story is done; finishing that story announces it.
  The validator checks the chapter's conditions against its own era.
- **Threads by era:** a life thread runs only in the life's own era unless it lists `"eras"`;
  one that starts in a later era sets itself up on its first day there.
- **NPCs by era:** `"homes_by_era"` (read through `Data.npc_home`) and `"lines_by_era"`.
- **Not before you've met (day 249):** `"not_yet"` in `table.json` lists who a life's story introduces, and at
  which step; until then they don't sit down unasked or ask you to supper. A bond's beat and a favour can have
  `"after": "<plot>:<step>"`, and a beat `"eras"`. Somebody who has left your table over something (`Table.is_cross`)
  asks nothing and remembers nothing.
- **Names and places in a sentence (day 249):** `Table.name_of(id)` is the short name once you know somebody
  (`"short"`, `"called_by"` in `npcs.json`); `Table.named(line, "{who}", id)` uses the whole name once.
  `Data.at_place(loc, era)` says "at the Café Guerbois", "on the Quai de Bourbon" (`"at"` in `locations.json`).
- **A day's event for one life (day 249):** `"who"`, `"not"` and `"as"` in `events.json` (`RandomEvents.words`).
- **Lasting choices:** a choice sets the flag `"<plot>:<choice>"`. Three hooks read it:
  `"intro_if"` / `"outro_if"` / `"objective_if"` on a step (`Plots.text`), `"lines_if"` on an NPC
  (`Game.talk_to`), and `"when"` on a life thread (`LifeThreads._after_choices`). The validator
  rejects flags that name no real choice.

### Recipe: a quarter that looks different in one era (day 170)

Add `"maps_by_era": {"<era>": {"map": [...], "buildings": [...]}}` to the scene file. The map must
be the same size and keep every door character, so residents, actions and travel still work.
`SceneMap.load_scene` applies it for `Game.era_id`; the world reloads the map when the era changes.
The validator checks each era's layout as a scene of its own.

### Recipe: a life place (day 175)

A place built around some lives' work rather than a quarter of the city: a scene file like any
other, plus:
- `reach.careers` / `reach.lives`: only those careers or lives are offered the way in
  (`SceneTravel.reachable`); `reach.by_life` gives a life its own label.
- On a location, `era_names` and `life_names`. A life name can be a string, a `"life:era"` key
  (Satie's 1925 stage), or a dictionary whose keys are story steps: the name changes once that
  step has happened (`{"": "Théâtre des Champs-Élysées", "baker:folies": "Folies Bergère"}`).
- On a prop, `lives` and `after_step` (`"plot:step"`): it appears only for those lives, once that
  event has happened. Finishing a step bumps the counter `step_done:<plot>:<step>`.
The validator checks every name, life and step these refer to.
