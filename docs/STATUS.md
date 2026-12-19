# Status — v2.3.1 released (day 84), 2026-12-19

**Stopping point:** v2.3.1 is complete, polished, tested on the target machine (in the background) and published. It's the "finished product" baseline to change from. Nothing is half-done.

| Item | State |
|---|---|
| Game | v2.3: everything through v2.2 plus visual polish (name tags, opaque panels, title layout, fitted menus) and decoupling (action providers). **1925/1925 tests passed** in Godot 4.8 on the target machine; visual smoke test clean (22 screens) |
| Where to start editing | **docs/ARCHITECTURE.md**: component map and how-to recipes |
| Testing | The *Test trigger* editor plugin is enabled: `tools/run_tests_background.sh tests` / `smoke` runs the engine tests while the editor stays in the background |
| GitHub | https://github.com/griffinrogersilver/laboheme: all branches, `checkpoints/day-04` … `day-84`, `release/v1.0.0` … `v2.3.0`, `backups` branch with bundles (tags inside) |
| Local | `C:\dev\bohemian-paris` (origin = laboheme), `C:\dev\bohemian-paris-backups` (bundles) |
| Docs | ARCHITECTURE, PLAN (v1.0–v2.3 schedules), DEVLOG (checkpoints 1–21 + notes), BALANCE, progress reports for days 1–84 |
| Waiting on the user | Optional: `git push origin --tags`. The VS Code "Trust this folder?" prompt, then `tools\open_vscode.bat`. To get a `.exe`: Godot → Editor → Manage Export Templates → Download and Install, then `tools\export_windows.bat`. `C:\dev\_to_delete\` (spare `.uid` copies) can be deleted |
