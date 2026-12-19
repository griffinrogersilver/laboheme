# Status — v2.1 released; v2.2 in progress (checkpoint day 76), 2026-12-19

**Stopping point:** checkpoint 19 (day 76). v2.1 is released; day 76 (Past lives keep their totals) is merged and tested (**1900/1900**, in the background). Nothing is half-done. Next: days 77–80 and v2.2.

| Item | State |
|---|---|
| Game | v2.1: gamepad rebinding, Life in numbers, plus everything through v2.0. **1896/1896 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (21 screens) |
| Testing | The *Test trigger* editor plugin is enabled: `tools/run_tests_background.sh tests` / `smoke` runs the engine tests while the editor stays in the background |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-72`, `release/v1.0.0` … `v2.1.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0–v2.1 schedules), DEVLOG (checkpoints 1–18 + notes), BALANCE, progress reports for days 1–75 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |

## Ideas for v2.2 (days 76–80, checkpoint day 76)
- A Windows build attached to a GitHub release, once export templates are installed.
