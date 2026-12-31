#!/usr/bin/env bash
# The author answers the first review: a second commit on pr-1-refund-retries
# that fixes the 4xx retries and the sleep after the last attempt, and still
# gives every attempt the full timeout.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-${WSKC_ROOT:-$HOME/wskc-review-crew}/refunds-client}"
cd "$TARGET"
current=$(git branch --show-current)
git switch -q pr-1-refund-retries
cp -R "$SRC/change-1-fixup/." .
git add refunds_client/client.py
git commit -q -m "Retry only timeouts, 429 and 5xx; no sleep after the last attempt"
{ python3 -m unittest discover -s tests 2>&1 || true; } | tail -1
git switch -q "$current"
git log --oneline main..pr-1-refund-retries
