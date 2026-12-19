# Status — v1.1 checkpoint (day 24), 2026-12-19

**Stopping point:** v1.1 features are complete, tested on the target machine and published.

| Item | State |
|---|---|
| Game | v1.1: NPC routines, procedural audio, balance pass, home furniture. 1422/1422 tests passed in Godot 4.8 on the target machine; visual smoke test clean (15 screens) |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-24`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN (v1.0 + v1.1 schedule), DEVLOG (checkpoints 1–6), BALANCE, progress reports every 5 days |
| Waiting on the user | `git push origin --tags` from their machine; the VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat` |

## Ideas for v1.2
- Generate era themes on a worker thread to remove the first-entry hitch.
- Seasons and weather (rain, snow) with visual and needs effects.
- Romance and rivalry as a second relationship axis.
- More story steps for the custom bohemian between Lost Hours beats.
- A Godot-native balance test that runs the bot inside the engine.
