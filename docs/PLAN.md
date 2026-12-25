# Bohemian Paris — Master Plan

A pixel-art life simulation (The Sims meets Stardew Valley, at lower fidelity) set in
bohemian Paris across five eras, 1872 → 1971. Built in **Godot 4.x / GDScript**.

> **About "days".** The schedule below is a list of 20 *development days*. Each day is a
> unit of work with an estimated effort in hours. Every 4th day is a **checkpoint**:
> a git tag `checkpoint/day-NN`, a DEVLOG entry recording the decisions and compromises
> made, and a portable `git bundle` backup. The **recovery point objective is exactly 4 days**:
> you can never lose more than 4 development days of work, because every 4-day boundary
> can be restored on its own (see README → "Recreate every 4-day checkpoint").

---

## 1. Design pillars

1. **Life sim first.** Needs (hunger, energy, social, inspiration, health) decay in real time;
   you eat, sleep, socialise, create, and pay rent. Poor needs → poor work.
2. **A bohemian career.** Six careers: **Painter, Poet, Bard → Musician, Writer, Vendor,
   Patron of the Arts**. Each has 10 ranks, its own actions, products and income.
3. **Five eras of Paris.** 1872 *Les Poètes Maudits*, 1874 *L'Impression*, 1887 *Montmartre*,
   1925 *Les Années Folles*, 1971 *Le Marais*. Each era has its own palette, prices,
   locations, NPCs and random events.
4. **Play as history.** Playable: Arthur Rimbaud, Paul Verlaine, Claude Monet, Vincent van Gogh,
   Gertrude Stein, Ernest Hemingway, F. Scott Fitzgerald, or your own invented bohemian.
   Jim Morrison appears as a **guest** (NPC cameo, 1971, with a short guest storyline).
5. **Plots.** Every historical character has a quest chain grounded in documented history.
   A separate, **non-historical main plot** — *The Lost Hours* (since day 241 *What Survives*) — belongs to the game itself
   and is available to every character.
6. **Pixel art with no external assets.** All sprites and tiles are generated at runtime from
   palette-indexed pixel strings, so the repo has no binary assets to license or lose.

## 2. Architecture

```
project.godot            autoloads: Data, Game, Pixel, Events
scripts/autoload/
  data.gd                loads every JSON file in data/
  game.gd                single source of truth: time, needs, money, skills, career, plots
  pixel.gd               palette + sprite/tile texture generation
  events.gd              global signal bus
scripts/systems/
  time_system.gd         clock, days, weekly rent
  needs_system.gd        decay and effects
  economy.gd             prices, works inventory, selling, rent
  leveling.gd            XP curves for skills and career ranks
  careers.gd             career actions and promotion
  plots.gd               quest engine (step conditions → rewards)
  random_events.gd       era-specific daily events
  save_load.gd           JSON save in user://
scripts/world/
  world.gd               draws district, buildings, doors; spawns NPCs
  player.gd, npc.gd
scripts/ui/
  hud.gd, action_menu.gd, dialogue.gd, title_screen.gd, journal.gd, toast.gd
data/                    JSON: eras, careers/*, characters, plots/*, npcs, events, items
tests/run_tests.gd       headless test suite (godot --headless -s tests/run_tests.gd)
```

All gameplay content lives in `data/*.json` so careers, eras and plots can be developed on
their own branches without code conflicts.

## 3. Git branch map

| Branch | Content |
|---|---|
| `main` | Released checkpoints only |
| `develop` | Integration branch |
| `feature/core-engine` | Project, autoloads, pixel art, world, player |
| `feature/time-needs` | Clock, needs |
| `feature/economy-money` | Money, rent, works, selling |
| `feature/leveling` | Skills XP, career ranks |
| `career/painter` `career/poet` `career/bard-musician` `career/writer` `career/vendor` `career/patron` | One per career |
| `feature/eras` | Five time periods |
| `feature/npcs-dialogue` | NPCs, relationships, dialogue |
| `feature/plot-engine` | Quest engine |
| `plot/rimbaud` `plot/verlaine` `plot/monet` `plot/van-gogh` `plot/stein` `plot/hemingway` `plot/fitzgerald` `plot/morrison-guest` | One per historical storyline |
| `plot/original-lost-hours` | The game's own non-historical plot |
| `feature/character-select` | Title and character-creation screen |
| `feature/random-events` | Era events |
| `feature/save-load` | Persistence |
| `feature/tests` | Headless test suite |
| `docs` | Plans, devlog, README |

Every branch is merged into `develop` with `--no-ff` (so the branch history remains visible),
and `develop` is merged into `main` at each checkpoint.

## 4. Day-by-day schedule (estimates)

| Day | Work | Est. hours | Branch(es) |
|---|---|---|---|
| 1 | Repo, plan, docs scaffold, `project.godot`, autoload skeletons, signal bus | 4 | `docs`, `feature/core-engine` |
| 2 | Palette, pixel-string sprite generator, tiles, 16×16 characters | 6 | `feature/core-engine` |
| 3 | District map, buildings & doors, camera, player movement, collisions | 6 | `feature/core-engine` |
| **4** | Clock (06:00–02:00 waking day), day counter, needs decay & effects, HUD bars — **CHECKPOINT 1** | 5 | `feature/time-needs` |
| 5 | Location action menus; actions consume time & change needs | 5 | `feature/time-needs` |
| 6 | Money, weekly rent, eviction, inventory of works, selling, era price scaling | 6 | `feature/economy-money` |
| 7 | Skill XP curve, levels 1–10, career rank promotion rules | 4 | `feature/leveling` |
| **8** | Painter & Poet careers (actions, works, ranks, income) — **CHECKPOINT 2** | 6 | `career/painter`, `career/poet` |
| 9 | Bard → Musician (auto-upgrade at rank 5 or in 1925/1971), Writer | 5 | `career/bard-musician`, `career/writer` |
| 10 | Vendor (buy low / sell high stall) and Patron (commission, salon, fund artists) | 6 | `career/vendor`, `career/patron` |
| 11 | Five eras: palettes, prices, locations, era travel | 6 | `feature/eras` |
| **12** | NPCs, wandering, relationships, dialogue — **CHECKPOINT 3** | 6 | `feature/npcs-dialogue` |
| 13 | Plot engine: steps, conditions, rewards, journal UI | 6 | `feature/plot-engine` |
| 14 | Rimbaud & Verlaine storylines | 4 | `plot/rimbaud`, `plot/verlaine` |
| 15 | Monet & Van Gogh storylines | 4 | `plot/monet`, `plot/van-gogh` |
| **16** | Stein, Hemingway, Fitzgerald storylines — **CHECKPOINT 4** | 5 | `plot/stein`, `plot/hemingway`, `plot/fitzgerald` |
| 17 | Morrison guest storyline; original plot *The Lost Hours* | 5 | `plot/morrison-guest`, `plot/original-lost-hours` |
| 18 | Title screen, character select & custom bohemian, random era events | 5 | `feature/character-select`, `feature/random-events` |
| 19 | Save/load, balancing pass, headless test suite | 5 | `feature/save-load`, `feature/tests` |
| **20** | Polish, documentation, README recreate script, release — **CHECKPOINT 5** | 4 | `docs` |
| | **Total** | **~102 h** | |

## 5. Checkpoint protocol (every 4 days, RPO = 4 days)

At the end of days 4, 8, 12, 16 and 20:
1. Merge feature branches → `develop` (`--no-ff`), run tests.
2. Merge `develop` → `main`, tag `checkpoint/day-NN`.
3. Append a DEVLOG entry: what was built, decisions, compromises.
4. Write `git bundle create backups/bohemian-paris-day-NN.bundle --all` (kept **outside** the repo
   next to it, so a lost clone or remote can still be restored).
5. Push all branches and tags to GitHub (once a remote is available).

## 6. Historical sourcing rules

Storylines use well-documented events only (dates, places, works), told at the level of a
biography's chapter headings. Characters are portrayed respectfully; sensitive events (the
1873 Brussels shooting, Van Gogh's illness, Morrison's death) are acknowledged briefly and
never played for spectacle. Dialogue is invented and clearly game fiction.

---

## v1.1 schedule (days 21–25)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 21 | NPC daily routines: 8 routine types, walking routes between doors, sleeping off-street | 5 | `feature/npc-schedules` |
| 22 | Procedural audio: a theme per era, city ambience, sound effects, mute | 5 | `feature/audio` |
| 23 | Balance pass: 30-day bot simulation per career and era, retune XP and income | 5 | `feature/balance-pass` |
| **24** | Home furniture (6 pieces, slots by lodging), test report file, test on the target machine — **CHECKPOINT 6** | 5 | `feature/home-interior`, `feature/test-report`, `chore/uids-v1.1` |
| 25 | Progress report for days 21–25, README update, release v1.1 | 2 | `docs` |

## v1.2 schedule (days 26–30)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 26 | Compose era themes on `WorkerThreadPool`, fade in, pre-compose the other eras | 2 | `feature/audio-thread` |
| 27 | Seasons (14 days each, seasonal palettes) and daily weather with needs effects, outdoor limits, winter heating and screen-space rain, snow and fog | 5 | `feature/weather` |
| **28** | Romance (fictional adults only) and rivalry, partner as muse, 3 new fictional characters — **CHECKPOINT 7** | 5 | `feature/relationships` |
| 29 | A storyline of its own for the custom bohemian, shaped by their calling | 4 | `plot/custom-bohemian` |
| 30 | In-engine balance test, tests on the target machine, progress report for days 26–30, release v1.2 | 3 | `feature/engine-balance-test`, `docs` |

## v1.3 schedule (days 31–35)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 31 | Era-specific climate weights, climate notes in the journal | 2 | `feature/era-climate` |
| **32** | Living art market: demand per work type, rival sales, recovery, collector crazes — **CHECKPOINT 8** | 3 | `feature/rival-market` |
| 33 | Story choices with consequences in five historical stories | 4 | `feature/story-choices` |
| 34 | Settings menu (audio buses, speed, large text, fullscreen) and gamepad support | 3 | `feature/settings` |
| 35 | Export presets; tests on the target machine (fixes: test wiring, market retune, S3TC); report 31–35; release v1.3 | 4 | `feature/export`, `fix/*`, `balance/market-v13`, `docs` |

## v1.4 schedule (days 36–40)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| **36** | Memoirs: lifetime milestones in the journal — **CHECKPOINT 9** | 3 | `feature/memoirs` |
| 37 | The annual Salon and exhibitions: submit a work by a deadline, jury verdict, Salon des Refusés | 4 | `feature/salon` |
| 38 | Commissions board: NPC requests for a specific work by a deadline | 4 | `feature/commissions` |
| 39 | First-day guide: contextual hints for new players, can be switched off in settings | 2 | `feature/guide` |
| **40** | Tests on the target machine, report 36–40, release v1.4 — **CHECKPOINT 10** | 3 | `docs` |

## v1.5 schedule (days 41–45)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 41 | Balance simulator models commissions and exhibitions; retune if needed | 2 | `balance/sim-v15` |
| 42 | Critics: a review after each exhibition verdict, moving demand for that kind of work | 3 | `feature/critics` |
| 43 | "A life so far": the journal reads your memoirs back as a short biography | 3 | `feature/biography` |
| **44** | Apprentices: from rank 7, take on a student for daily fame and a little income — **CHECKPOINT 11** | 3 | `feature/apprentice` |
| 45 | Tests on the target machine, report 41–45, release v1.5 | 3 | `docs` |

## v1.6 schedule (days 46–50)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 46 | Past lives: retire from Settings, the biography as an epilogue, "Past lives" on the title screen | 3 | `feature/past-lives`, `feature/smoke-epilogue` |
| 47 | Critics remember you: per-era favor that nudges juries and colors reviews | 2 | `feature/critic-memory` |
| **48** | Collectors lend a canvas to exhibitions — **CHECKPOINT 12** | 2 | `feature/loans` |
| 49 | The season in review: a card summing up each season | 2 | `feature/season-review` |
| 50 | Tests on the target machine, report 46–50, release v1.6 | 3 | `docs` |

## v1.7 schedule (days 51–55)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 51 | The season review counts commission fees and medal prizes | 1 | `feature/season-income` |
| **52** | Vendors sell to the crowd at an exhibition's opening day — **CHECKPOINT 13** | 2 | `feature/opening-stall` |
| 53 | Balance simulator models apprentices and opening-day stalls (no retune needed) | 1 | `balance/sim-v17` |
| 54 | Background testing (editor plugin + script); Past lives filters | 3 | `feature/test-trigger`, `feature/lives-filter` |
| 55 | Tests on the target machine, report 51–55, release v1.7 | 3 | `docs` |

## v1.8 schedule (days 56–60)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| **56** | Rivals enter the same exhibitions; only one medal — **CHECKPOINT 14** | 2 | `feature/rival-entries` |
| 57 | Patrons host a vernissage for an artist they fund | 2 | `feature/vernissage` |
| 58 | Works tab advice: best buyer today, open shows and commissions each work fits | 2 | `feature/works-advice` |
| 59 | The collection's market: weekly drift and rare discoveries | 2 | `feature/collection-market` |
| 60 | Tests on the target machine (in the background), report 56–60, release v1.8 — **CHECKPOINT 15** | 3 | `docs` |

## v1.9 schedule (days 61–65)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 61 | Simulator models vernissages and the collection market; the weekly swing made even (it had doubled the trend) | 2 | `balance/sim-v19` |
| 62 | Famous rivals: medals they take make them stronger | 2 | `feature/rival-fame` |
| 63 | "Upcoming" dates in the journal's Life tab | 2 | `feature/calendar` |
| **64** | Smoke test, screenshot — **CHECKPOINT 16** | 1 | `docs` |
| 65 | Tests, report 61–65, release v1.9 | 2 | `docs` |

## v2.0 schedule (days 66–70)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 66 | Historical codas in the epilogue | 1 | `feature/codas` |
| 67 | Key rebinding (Settings → Controls) | 3 | `feature/keybinds` |
| **68** | Controls screenshot; the HUD help line follows rebinds — **CHECKPOINT 17** | 1 | `feature/smoke-controls`, `fix/help-line` |
| 69 | Settings toggle for weather effects | 1 | `feature/fx-toggle` |
| 70 | Tests, report 66–70, release v2.0 | 2 | `docs` |

## v2.1 schedule (days 71–75)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 71 | Gamepad button rebinding | 2 | `feature/pad-rebind` |
| **72** | Controls screenshot with the gamepad section — **CHECKPOINT 18** | 1 | `docs` |
| 73 | Balance simulator models a keen rivalry (no retune needed) | 1 | `balance/sim-rivals` |
| 74 | "Life in numbers" in the journal's Life tab | 1 | `feature/life-numbers`, `fix/numbers-plural` |
| 75 | Tests, report 71–75, release v2.1 | 2 | `docs` |

## v2.2 schedule (days 76–80)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| **76** | Past lives keep their Life in numbers — **CHECKPOINT 19** | 1 | `feature/lives-numbers` |
| 77 | How to play (title screen and Settings), filled in from the current keys | 2 | `feature/how-to-play` |
| 78 | Three save slots (slot 1 = the original save file) | 3 | `feature/save-slots` |
| 79 | How to play screenshot | 1 | `feature/smoke-help` |
| 80 | Tests, report 76–80, release v2.2 — **CHECKPOINT 20** | 2 | `docs` |

## v2.3 schedule (days 81–85): polish and decoupling

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 81 | Polish: `name_tag.gd` (names under the feet, wider signs), opaque panels, title pages above the skyline with one Back button | 2 | `polish/name-tags`, `fix/name-tag-typing` |
| 82 | Decoupling: `action_providers.gd` registry; `docs/ARCHITECTURE.md` | 3 | `refactor/action-providers`, `docs-architecture` |
| 83 | Polish: place menus fit their contents | 1 | `polish/menu-height` |
| **84** | Screenshots refreshed, release v2.3 — **CHECKPOINT 21** | 1 | `docs` |

## v2.4 schedule (days 85–88): more decoupling

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 85 | Journal sections registry (Life tab built from the systems' own `journal_section()`) | 2 | `refactor/journal-sections` |
| 86 | `toast_stack.gd` component; `UiKit.scroll_text` replaces three copies | 2 | `polish/ui-components` |
| 87 | Guard: every Game var is saved or declared runtime-only, and reset for a new life | 1 | `guard/state-fields` |
| **88** | Architecture guide updated, release v2.4 — **CHECKPOINT 22** | 1 | `docs` |

---

# v3 — The Seine, then the lives (requested 2026-12-19, day 89)

The user's brief, in short: much more detail on the streets, starting with **one area by the
Seine** (varied 1800s and 1920s façades side by side, windows, stalls, café terraces, fairy
lights at night, a Van Gogh night palette, real day and night); a **Sims 2 console-style hub**
in a lower corner that cycles through stats; a **time hub** in the top right; **icons on every
action** showing what it raises and lowers; **biographical homes** for every character; many
more **historical artists' lives** with their real major events (accurate, e.g. Brussels 1873
for Rimbaud and Verlaine); **rural scenes** later (Monet's countryside); **Bob Dylan** as
unlockable post-game content.

Scenes become data so new places (countryside, Giverny) are added as files, not code.

## v3.0 schedule — the Seine scene (days 89–100)

| Day | Work | Est. hours | Branch |
|---|---|---|---|
| 89 | This plan; scenes as data (`data/scenes/seine.json`), world loads a scene | 3 | `feature/scene-data` |
| 90 | Façade kit: Haussmann stone with balconies, old plaster with shutters, half-timbered, 1920s Art Deco shopfronts; windows | 4 | `feature/facades` |
| 91 | The quay: bouquinistes' green boxes, steps, plane trees, boats on the river, the bridge | 4 | `feature/quay` |
| **92** | Street furniture: café terraces, flower and market stalls, Morris column, benches — **CHECKPOINT 23** | 3 | `feature/street-props` |
| 93 | Day and night: a light curve over the day, Van Gogh night palette, glowing lamps and lit windows | 4 | `feature/day-night` |
| 94 | Fairy lights over terraces in the evening | 2 | `feature/fairy-lights` |
| 95 | Time hub (top right): clock face with sun and moon, day, time of day, hours passed | 2 | `feature/time-hub` |
| **96** | Sims 2-style hub (lower left): cycle Needs / Mood / Skills / Career / People / Money — **CHECKPOINT 24** | 4 | `feature/stat-hub` |
| 97 | Effect icons on every action (needs, skills, money, fame: up and down) | 3 | `feature/effect-icons` |
| 98 | **Real history** (requested mid-v3): dated history cards for every life — Stein sees the Germans enter Paris, Hemingway reports the Spanish Civil War, Brussels 1873 for Rimbaud and Verlaine, Monet's Water Lilies gift, Van Gogh's Arles — plus era events for everyone; `docs/HISTORY.md` | 4 | `feature/history` |
| 99 | The easel by the Seine: outdoor activity spots in the scene, not only doors | 3 | `feature/outdoor-spots` |
| 100 | Biographical homes: where each character and NPC sleeps, from the record | 3 | `feature/bio-homes` |
| **101** | Tests, smoke, reports, release v3.0 — **CHECKPOINT 25** | 3 | `docs` |

## v3.1+ — the lives (days 102 onward, estimate ~20 days)

Progress: day 102 era 1947 (Saint-Germain-des-Prés); day 103 Beauvoir and Sartre; day 104
Picasso in 1925 — checkpoint 26. Next: day 105 a 1929 era (Montparnasse and the Surrealists)
for **Salvador Dalí** (*Un Chien Andalou*, Gala), day 106 history inside the eras (mid-story
cards), day 107 countryside scenes, day 108 checkpoint 27 and v3.1 release.
Day 106 became **Le Jeu des Bohèmes**, the café card game (requested 2026-12-19); history
inside the eras moves to day 107 and the countryside to v3.2.


- **Accurate arcs for the existing lives**, with sources in `docs/HISTORY.md`. Rimbaud: Paris from
  September 1871, *Le Bateau ivre*, London with Verlaine (1872–73); in **Brussels, 10 July 1873,
  Verlaine shoots Rimbaud in the wrist** and is imprisoned; *Une saison en enfer* (1873); the
  poet's career ends at about twenty; Africa as an epilogue or end-game return. Verlaine: married
  to Mathilde Mauté, living with her parents on rue Nicolet, their son Georges born October 1871.
- **New playable lives:** Simone de Beauvoir, Jean-Paul Sartre, Salvador Dalí, Pablo Picasso,
  then more artists of 1872–1971, each with documented major events as story beats and their
  own history cards (the occupation and liberation for Beauvoir and Sartre, Guernica in 1937 for
  Picasso, and so on).
- **History inside the eras, not only after:** more mid-story cards tied to plot steps, so the
  wider world presses in while you play (the 1873 crash, the Dreyfus affair, May 1968).
- **Countryside scenes:** Monet's Argenteuil and Giverny, rural France.
- **Bob Dylan, post-game unlock:** a folk-singer life built only from his documented public
  career (e.g. his 1966 Paris Olympia concert). He is a living person, so no invented private life.

## v3.2 — the countryside (days 109–112)

| Day | Work | Branch |
|---|---|---|
| 109 | Scenes you can travel between: `Game.scene_id`, a station on the Seine, trains (`scene_travel.gd`), residents per scene | `feature/scene-travel` |
| 110 | Argenteuil (1872, 1874) | `feature/scene-travel` |
| 111 | Giverny (1925, 1929) | `feature/giverny` |
| **112** | Docs, checkpoint 28 — **CHECKPOINT 28** | `docs-v32-scenes` |

Next: more lives and scenes (Montmartre's Moulin de la Galette, Auvers-sur-Oise for Van Gogh's
last weeks), and Monet's own story linked to Argenteuil.

## v3.2 continued (days 113–116)

| Day | Work | Branch |
|---|---|---|
| 113 | Montmartre (1874, 1887), by omnibus; scenes say where you leave and arrive; era-only props | `feature/montmartre` |
| 114 | Auvers-sur-Oise (1872, 1874): Cézanne, Gachet, Daubigny, Pissarro | `feature/auvers` |
| 115 | Polish: the Hanged Man's House, Monet's Paris room | `polish/auvers-monet` |
| **116** | Checkpoint 29 | `docs-cp29` |

## v3.2 lives (days 117–120)

| Day | Work | Branch |
|---|---|---|
| 117 | Suzanne Valadon (1887) | `plot/valadon-baker` |
| 118 | Josephine Baker (1925) | `plot/valadon-baker` |
| 119 | Toulouse-Lautrec (1887) | `plot/lautrec` |
| **120** | Checkpoint 30 | `docs` |
