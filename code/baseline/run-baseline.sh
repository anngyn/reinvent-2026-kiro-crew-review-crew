#!/usr/bin/env bash
# Control run: the same model and the same review instructions in plain
# kiro-cli, with no crew memory, lessons or skills. Uses its own clone so its
# git notes never reach the crew's repo.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/../crew/env.sh"

B="$WSKC_ROOT/baseline"
mkdir -p "$B/kiro/steering"
cp "$HERE/../crew/steering/review-crew.md" "$B/kiro/steering/"
if [ ! -d "$B/repo" ]; then
  git clone -q "$WSKC_REPO" "$B/repo"
  git -C "$B/repo" branch -q pr-1-refund-retries origin/pr-1-refund-retries
  git -C "$B/repo" branch -q pr-2-ledger-client origin/pr-2-ledger-client
fi

cd "$B/repo"
start=$(date +%s)
KIRO_HOME="$B/kiro" kiro-cli chat --no-interactive --trust-all-tools \
  --model "$WSKC_MODEL" "$(cat "$HERE/../prompts/review-pr-2.md")" \
  >"$B/review-pr-2.txt" 2>&1 || true
echo "baseline review took $(( $(date +%s) - start )) s"
git notes --ref=review show pr-2-ledger-client || echo "(no note written)"
