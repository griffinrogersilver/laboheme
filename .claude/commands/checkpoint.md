---
description: Make the 4-day checkpoint (branch + bundle) and push it
argument-hint: <day number, e.g. 108>
---

Make checkpoint for day $ARGUMENTS.

1. Make sure tests pass (headless or `tools/run_tests_background.sh tests`) and the work is committed.
2. Create the branch `checkpoints/day-$ARGUMENTS` at the current commit (zero-pad to 2 digits
   below 10) and push it to origin.
3. If running on the owner's PC, write a bundle to
   `C:\dev\bohemian-paris-backups\bohemian-paris-day-$ARGUMENTS.bundle` (all branches except `backups`).
4. Add a checkpoint entry to docs/DEVLOG.md (number, day, what it restores, test count), commit, push.
