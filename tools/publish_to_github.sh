#!/usr/bin/env bash
# Creates a NEW, private GitHub repository (isolated from your other projects) and pushes
# every branch and tag. Needs the GitHub CLI (gh) logged in: `gh auth login`.
# Usage: tools/publish_to_github.sh [repo-name]
set -euo pipefail
NAME="${1:-bohemian-paris}"
cd "$(dirname "$0")/.."
if ! git remote get-url origin >/dev/null 2>&1 || git remote get-url origin | grep -q bundle; then
  git remote remove origin 2>/dev/null || true
  gh repo create "$NAME" --private --description "Pixel-art bohemian life sim across five eras of Paris (Godot 4)" --source . --remote origin
fi
git push origin --all
git push origin --tags
gh repo view --web || true
