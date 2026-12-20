---
description: Move a proven component into the shared studio_core addon (for the next game)
argument-hint: <script path, e.g. scripts/ui/toast_stack.gd>
---

Move $ARGUMENTS into `addons/studio_core/` so future games can reuse it.

1. Check it doesn't depend on this game's `Game`/`Data` state, data files or scenes. If it
   does, turn those into `@export` vars, constructor arguments or signals first.
2. If `addons/studio_core` doesn't exist yet, stop and tell the owner it needs a
   `studio_core` repo added as a git submodule first.
3. Move it to `addons/studio_core/<area>/`, keep its `class_name`, update every reference,
   and add its tests to the addon.
4. Run the full test suite, then commit inside the submodule, push, and commit the new
   submodule pointer here.
