#!/usr/bin/env bash
# Recreates every 4-day checkpoint of Bohemian Paris as its own folder.
#
# Usage:
#   tools/recreate_checkpoints.sh [SOURCE] [OUT_DIR]
#     SOURCE   a git URL (e.g. https://github.com/<you>/bohemian-paris.git)
#              or a git bundle (e.g. C:/dev/bohemian-paris-backups/bohemian-paris-day-20.bundle)
#              default: the GitHub remote "origin" of the current clone
#     OUT_DIR  where to put the checkpoints (default: ./recreated)
#
# Result: OUT_DIR/day-04, day-08, day-12, day-16, day-20 — each a full checkout of the
# matching tag, plus OUT_DIR/repo (a complete clone with every branch and tag).
# The recovery point objective is 4 days: no checkpoint is more than 4 development days
# from the next, and each bundle in bohemian-paris-backups restores everything up to it.
set -euo pipefail
SRC="${1:-$(git remote get-url origin 2>/dev/null || echo ../bohemian-paris-backups/bohemian-paris-day-20.bundle)}"
OUT="${2:-recreated}"
mkdir -p "$OUT"
if [ ! -d "$OUT/repo/.git" ]; then
  git clone --quiet "$SRC" "$OUT/repo"
fi
cd "$OUT/repo"
git fetch --quiet origin '+refs/heads/*:refs/remotes/origin/*' '+refs/tags/*:refs/tags/*'
for b in $(git branch -r | grep -v HEAD | sed 's#origin/##'); do
  git show-ref -q --verify "refs/heads/$b" || git branch -q --track "$b" "origin/$b"
done
for tag in $(git tag -l 'checkpoint/day-*' | sort); do
  day="${tag#checkpoint/}"
  if [ ! -d "../$day" ]; then
    git worktree add --quiet --detach "../$day" "$tag"
  fi
  echo "recreated $tag -> $OUT/$day ($(git log -1 --format='%h %s' "$tag"))"
done
echo "Branches: $(git branch | wc -l)   Tags: $(git tag | wc -l)"
