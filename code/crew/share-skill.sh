#!/usr/bin/env bash
# Share an approved skill with the team by committing it to the repository,
# where every teammate's crew finds it as a project skill once they trust the
# repo. Kiro Crew loads <project>/.kiro/skills/ only for a trusted project.
#   ./share-skill.sh <path/to/SKILL.md> <repo> [slug]
set -euo pipefail
src="$1"
repo="$2"
slug="${3:-$(basename "$(dirname "$src")")}"
dest="$repo/.kiro/skills/$slug"
mkdir -p "$dest"
cp "$src" "$dest/SKILL.md"
git -C "$repo" add ".kiro/skills/$slug/SKILL.md"
git -C "$repo" -c user.name="An (payments owner)" -c user.email="an@example.com" \
  commit -q -m "Share review skill: $slug"
git -C "$repo" log --oneline -1
git -C "$repo" show --stat --format= HEAD
