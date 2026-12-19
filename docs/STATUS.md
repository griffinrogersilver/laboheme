# Status — v1.6 released; v1.7 in progress (checkpoint day 52), 2026-12-19

**Stopping point:** checkpoint 13 (day 52). v1.6 is released; days 51–52 of v1.7 (season income, opening-day stalls) are merged, tested (**1811/1811** in Godot 4.8 on the target machine) and saved locally and on GitHub. Day 53 (the balance simulator now models apprentices and opening stalls; no retune needed) is merged on top. Nothing is half-done. Next: days 54–55, then the report for days 51–55 and v1.7.

| Item | State |
|---|---|
| Game | v1.6: past lives and epilogues, critics who remember you, loans from your collection, the season in review (on top of v1.5's critics, biography and apprentices, and v1.4's memoirs, exhibitions, commissions and guide). **1802/1802 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (20 screens) |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-48`, `release/v1.0.0` … `v1.6.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0–v1.6 schedules), DEVLOG (checkpoints 1–12 + notes), BALANCE, progress reports for days 1–50 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |

## Remaining ideas for v1.7 (days 53–55)
- A "Hall of past lives" with filters by era and career.
- A Windows build attached to a GitHub release, once export templates are installed.
