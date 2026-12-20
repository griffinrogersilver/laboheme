---
description: Get a release ready (does not publish)
argument-hint: <version, e.g. 3.1.0>
---

Get release v$ARGUMENTS ready. Do NOT push a `release/` branch or tag: that publishes it.

1. `main` is clean and pushed; the latest CI run on `main` is green.
2. Run `python3 tests/validate_data.py` and the engine tests; record the test count.
3. Run the visual smoke test in the background (`tools/run_tests_background.sh smoke`) if the
   editor is open; otherwise say it still needs doing.
4. Update docs/STATUS.md and the README "what's new" for v$ARGUMENTS; draft release notes
   from commits since the last `release/` branch.
5. Commit, push, and finish with the exact command the owner runs to publish:
   `git push origin main:release/v$ARGUMENTS`
