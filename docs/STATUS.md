# Status — v1.5 released (day 45), 2026-12-19

**Stopping point:** v1.5 is complete, tested on the target machine and published. Nothing is half-done.

| Item | State |
|---|---|
| Game | v1.5: critics and scandals, a biography from your memoirs, apprentices, and a market-aware balance simulator (on top of v1.4's memoirs, exhibitions, commissions and guide). **1769/1769 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (19 screens) |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-44`, `release/v1.0.0` … `v1.5.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0–v1.5 schedules), DEVLOG (checkpoints 1–11 + notes), BALANCE, progress reports for days 1–45 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\uidtmp` (spare copies of `.uid` files) can be deleted |

## Ideas for v1.6 (days 46–50)
- Patrons and vendors get their own goals: a patron's collection shown at an exhibition, a vendor's stall at the 1889-style fair.
- Critics remember you: a critic who praised you once is likelier to come back.
- An end-of-life epilogue that closes a life with the biography and lets you start a new bohemian.
- A Windows build attached to a GitHub release, once export templates are installed.
