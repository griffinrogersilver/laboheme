# Status — paused 2026-12-19 01:06 (Pacific), resuming ~03:41

**Stopping point:** release 1.0 is complete, tested and published. Nothing is half-done.

| Item | State |
|---|---|
| Game | v1.0 playable; 293/293 tests passed in Godot 4.8 on the target machine; visual smoke test clean |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, checkpoint branches, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (clone, origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | PLAN, DEVLOG (checkpoints 1–5), progress reports every 5 days, README |
| Waiting on the user | push tags from their machine (`git push origin --tags`); answer the VS Code "Trust this folder?" prompt, then run `tools\open_vscode.bat` |

## Next work after the pause (version 1.1, days 21–24 → checkpoint day 24)
1. `feature/npc-schedules`: NPCs move between haunts by time of day (café in the morning, salon at night).
2. `feature/audio`: generated ambient sound and UI clicks (no third-party assets).
3. `feature/balance-pass`: an automated 30-day simulation per career to tune prices, XP and rent.
4. `feature/home-interior`: furniture bought with money, raising sleep and inspiration.
5. Checkpoint `day-24` plus a progress report for days 21–25.
