# Status — v2.2 released (day 80), 2026-12-19

**Stopping point:** v2.2 is complete, tested on the target machine (in the background) and published. Nothing is half-done.

| Item | State |
|---|---|
| Game | v2.2: three save slots, How to play, comparable past lives, plus everything through v2.1. **1913/1913 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (22 screens) |
| Testing | The *Test trigger* editor plugin is enabled: `tools/run_tests_background.sh tests` / `smoke` runs the engine tests while the editor stays in the background |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-80`, `release/v1.0.0` … `v2.2.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0–v2.2 schedules), DEVLOG (checkpoints 1–20 + notes), BALANCE, progress reports for days 1–80 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |

## Ideas for v2.3 (days 81–85, checkpoint day 84)
- A Windows build attached to a GitHub release, once export templates are installed.
- Playtesting notes from a real session would be the best guide for what comes next.
