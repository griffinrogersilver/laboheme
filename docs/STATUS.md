# Status — v1.8 released; v1.9 in progress (checkpoint day 64), 2026-12-19

**Stopping point:** checkpoint 16 (day 64). v1.8 is released; days 61–63 of v1.9 (collection market fix, famous rivals, Upcoming dates) are merged and tested (**1863/1863**, in the background). Nothing is half-done. Next: day 65, the report for days 61–65 and v1.9.

| Item | State |
|---|---|
| Game | v1.8: rivals at the exhibitions, patrons' vernissages, advice on every unsold work, a market for your collection (on top of v1.7's season income, opening stalls and Past lives filters). **1850/1850 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (20 screens) |
| Testing | The *Test trigger* editor plugin is enabled: `tools/run_tests_background.sh tests` / `smoke` runs the engine tests while the editor stays in the background |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-60`, `release/v1.0.0` … `v1.8.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0–v1.8 schedules), DEVLOG (checkpoints 1–15 + notes), BALANCE, progress reports for days 1–60 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |

## Ideas for v1.9 (days 61–65, checkpoint day 64)
- Teach the balance simulator about rival entries, vernissages and collection drift.
- Rivals' own careers: a rival who keeps winning medals becomes famous (and their price rises).
- A Windows build attached to a GitHub release, once export templates are installed.
