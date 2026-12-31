#!/usr/bin/env bash
# Build a local git repo with a main branch and two pull-request branches.
#   pr-1-refund-retries  adds retries to RefundsClient
#   pr-2-ledger-client   adds a new LedgerClient that retries timeouts
# Usage: ./make-repo.sh [target-dir]   (default: $WSKC_ROOT/refunds-client)
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-${WSKC_ROOT:-$HOME/wskc-review-crew}/refunds-client}"

if [ -e "$TARGET" ]; then
  echo "refusing to overwrite $TARGET; remove it first" >&2
  exit 1
fi
mkdir -p "$TARGET"
cd "$TARGET"

git init -q -b main
git config user.name "Maya (author)"
git config user.email "maya@example.com"

cp -R "$SRC/base/." .
git add -A
git commit -q -m "Refunds client: create_refund with idempotency key"

git switch -q -c pr-1-refund-retries
cp -R "$SRC/change-1-refund-retries/." .
git add -A
git commit -q -m "Retry refunds on transient failures"

git switch -q main
git switch -q -c pr-2-ledger-client
cp -R "$SRC/change-2-ledger-client/." .
git add -A
git commit -q -m "Add ledger client with timeout retries"

git switch -q main
git log --oneline --all --graph
for b in pr-1-refund-retries pr-2-ledger-client; do
  git switch -q "$b"
  { python3 -m unittest discover -s tests 2>&1 || true; } | tail -1 | sed "s/^/$b: /"
done
git switch -q main
