# Status — v2.4 released (day 88), 2026-12-19

**Stopping point:** v2.4 is complete, polished, tested on the target machine (in the background) and published. It's the "finished product" baseline to change from. Nothing is half-done.

| Item | State |
|---|---|
| Game | v2.4: everything through v2.3 plus journal sections, toast and scroll-text components, and a save-state guard. **2070/2070 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (22 screens) |
| Where to start editing | **docs/ARCHITECTURE.md**: component map and how-to recipes |
| Testing | The *Test trigger* editor plugin is enabled: `tools/run_tests_background.sh tests` / `smoke` runs the engine tests while the editor stays in the background |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-88`, `release/v1.0.0` … `v2.4.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | ARCHITECTURE, PLAN (v1.0–v2.3 schedules), DEVLOG (checkpoints 1–22 + notes), BALANCE, progress reports for days 1–88 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |
