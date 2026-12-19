# Status — v1.9 released; v2.0 in progress (checkpoint day 68), 2026-12-19

**Stopping point:** checkpoint 17 (day 68). v1.9 is released; days 66–68 of v2.0 (historical codas, key rebinding, a help line that follows the keys) are merged and tested (**1879/1879**, in the background). Nothing is half-done. Next: days 69–70 and v2.0.

| Item | State |
|---|---|
| Game | v1.9: the collection market fixed (no double appreciation), famous rivals, Upcoming dates in the journal (on top of v1.8's rivals at the shows, vernissages, works advice and collection market). **1863/1863 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (20 screens) |
| Testing | The *Test trigger* editor plugin is enabled: `tools/run_tests_background.sh tests` / `smoke` runs the engine tests while the editor stays in the background |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-64`, `release/v1.0.0` … `v1.9.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0–v1.9 schedules), DEVLOG (checkpoints 1–16 + notes), BALANCE, progress reports for days 1–65 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |

## Ideas for v2.0 (days 66–70, checkpoint day 68)
- A proper ending for each historical character's story arc in the epilogue.
- An in-game options screen for key rebinding.
- A Windows build attached to a GitHub release, once export templates are installed.
