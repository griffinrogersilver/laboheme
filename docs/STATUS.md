# Status — v2.0 released (day 70), 2026-12-19

**Stopping point:** v2.0 is complete, tested on the target machine (in the background) and published. Nothing is half-done.

| Item | State |
|---|---|
| Game | v2.0: historical codas in the epilogue, key rebinding, a weather-effects toggle, on top of everything through v1.9. **1882/1882 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (21 screens) |
| Testing | The *Test trigger* editor plugin is enabled: `tools/run_tests_background.sh tests` / `smoke` runs the engine tests while the editor stays in the background |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-68`, `release/v1.0.0` … `v2.0.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0–v2.0 schedules), DEVLOG (checkpoints 1–17 + notes), BALANCE, progress reports for days 1–70 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |

## Ideas for v2.1 (days 71–75, checkpoint day 72)
- Gamepad button rebinding.
- Rival entries and fame in the balance simulator (it would need a model of rivalries).
- A Windows build attached to a GitHub release, once export templates are installed.
