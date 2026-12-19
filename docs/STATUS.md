# Status — v1.7 released (day 55), 2026-12-19

**Stopping point:** v1.7 is complete, tested on the target machine and published. Nothing is half-done.

| Item | State |
|---|---|
| Game | v1.7: season income, vendors' opening-day stalls, Past lives filters, plus background testing (on top of v1.6's past lives, critic memory, loans and season reviews). **1818/1818 tests passed** in Godot 4.8 on the target machine, run in the background; visual smoke test clean (20 screens) |
| Testing | The *Test trigger* editor plugin is enabled: `tools/run_tests_background.sh tests` / `smoke` runs the engine tests while the editor stays in the background |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-52`, `release/v1.0.0` … `v1.7.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0–v1.7 schedules), DEVLOG (checkpoints 1–13 + notes), BALANCE, progress reports for days 1–55 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |

## Ideas for v1.8 (days 56–60, checkpoint day 56)
- Rivals enter the same exhibitions and can beat you to a medal.
- Patrons host a vernissage for an artist they fund.
- A Windows build attached to a GitHub release, once export templates are installed.
