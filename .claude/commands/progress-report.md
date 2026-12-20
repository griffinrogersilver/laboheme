---
description: Write the 5-day progress report in this project's format and push it
---

1. Find the newest `docs/progress/days-NN-NN.md`. The new report covers the next five
   planned days (see docs/PLAN.md and docs/STATUS.md for the current day number).
2. Gather from git: commits and branches since that report (`git log --all --since=…`,
   `git branch -a`), plus the latest test count from `test_output.txt` or the CI run.
3. Write `docs/progress/days-AA-BB.md` in the same format as the last one:
   - `# Progress report — days AA–BB (<theme>)`
   - **Done**: a table of Day | Branch | What
   - **Decisions**: choices made and why, including anything decided without asking
   - **Verified**: test count and Godot version; smoke test result
   - any compromises, open questions, or things waiting on the owner
4. Add a row to the table in `docs/progress/README.md` and update the README's report list.
5. Commit as `docs: progress report days AA–BB` and push the branch.
