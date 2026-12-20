# studio_core candidates: what this game can give the next ones

Bohemian Paris is the first of many games. This page lists which parts could move into a
shared `studio_core` addon (a git submodule in each game), and what each one needs first.
**Nothing moves yet.** Per CLAUDE.md, extraction starts when the next game starts
(use `/extract-to-core`). Coupling counts are references to `Game.` / `Data.` / `Events.`.

## Tier 1: ready almost as they are (no `Game` or `Data` references)

| Part | File | What it gives a new game | Work before moving |
|---|---|---|---|
| **Test trigger** | `addons/test_trigger/` + `tools/run_tests_background.sh` | Runs test scenes while the editor stays in the background. Fits the "don't take over the screen" rule in every game | None. Already an addon |
| **Test harness** | `tests/run_tests.gd` (`check()`, pass/fail count, exit code) | Headless tests with no third-party framework; CI reads the exit code | Split the harness (about 30 lines) from this game's tests |
| **CI pipeline** | `.github/workflows/ci.yml` | Tests on every push, builds on `release/` | Make the preset names and exe name variables |
| **UI kit** | `scripts/ui/ui_kit.gd` | Theme colours and widget constructors | Move colours into a Theme resource so each game sets its own look |
| **Toast stack** | `scripts/ui/toast_stack.gd` | Stacked notices | Needs one `toast` signal; bring a minimal `Events` with it |
| **Effect chips** | `scripts/ui/effect_chips.gd` | Small +/- stat chips | None |
| **Registries** | `scripts/systems/action_providers.gd`, `scripts/ui/journal_sections.gd` | The plug-in pattern: systems register themselves instead of being hard-wired | Generalise into one `Registry` helper |
| **Key rebinding** | `scripts/systems/keybinds.gd` | Rebinding with swap-on-conflict | Make `REBINDABLE`/`LABELS` passed in instead of constants |
| **Day/night lighting** | `scripts/world/daylight.gd`, `night_lights.gd`, `fairy_lights.gd` | Time-of-day tint and lamps | Take the time of day as an input |
| **Name tags** | `scripts/world/name_tag.gd` | Labels over characters | None |

## Tier 2: worth sharing after a small refactor

| Part | File | Tied to this game by | Refactor |
|---|---|---|---|
| **Modal base** | `scripts/ui/modal.gd` | `Game.ui_lock` for pausing | Move the pause lock into a small core `PauseLock` autoload |
| **Save slots** | `scripts/systems/save_load.gd` | `Game` state, `FIELDS`, era names | Keep three-slot JSON saving in core; each game supplies its object, field list and slot label |
| **Settings menu** | `scripts/ui/settings_menu.gd` | `Game` flags, the save/load buttons | Split generic settings (volumes, fullscreen, large text, keys) from game-specific rows added through a hook |
| **Procedural audio** | `scripts/autoload/audio.gd` | `Game.minute` for night | Split the synth and music generator (core) from the era themes (game); pass in "is night" |
| **Pixel art generator** | `scripts/autoload/pixel.gd` | The sprites themselves | Core gets the palette-string renderer; each game keeps its own sprite definitions |
| **Weather effects** | `scripts/world/weather_fx.gd` | `Game.running`, `weather_fx_enabled`, `ui_lock` | Turn those flags into exports or setters |
| **XP curve** | `scripts/systems/leveling.gd` | Overall-level formula | Core keeps the curve; the overall level stays in the game |
| **Balance simulator** | `tools/balance_sim.py` | Mirrors this game's formulas | Share the method (a bot plays N days, report per role), not the file |

## Stays in Bohemian Paris

Game, Data, careers, economy, plots, exhibitions, critics, relationships, commissions, history,
memoirs, the journal and every era-, place- or story-specific screen. Patterns from them
(content as JSON, systems that never touch UI, `cond_met` as a condition language) belong in
the shared CLAUDE.md conventions rather than in code.

## Suggested order when game 2 starts
1. Test trigger, test harness and CI (they make everything else safe to move).
2. UI kit, modal and toast stack (every game needs menus and notices).
3. Save slots and the settings menu.
4. Audio and the pixel generator, if game 2 also generates its own art and sound.
