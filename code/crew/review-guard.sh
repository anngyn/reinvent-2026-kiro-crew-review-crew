#!/bin/sh
# PreToolUse guard for the review crew. Reads the tool call as JSON on stdin.
# Exit 2 blocks the call and the first stderr line goes back to the model.
# Exit 0 allows it. Pattern matching on a command line is friction, not a
# security boundary: the real boundary is the crew's GitHub permissions.
input=$(cat)
cmd=$(printf '%s' "$input" | /usr/bin/python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)
ti = data.get("tool_input") or {}
print(ti.get("command") or "")
')

if printf '%s' "$cmd" | grep -Eq 'git[[:space:]]+(merge|push|rebase|reset|cherry-pick)([[:space:]]|$)|git[[:space:]]+(branch[[:space:]]+-[fFdD]|update-ref)|gh[[:space:]]+pr[[:space:]]+(merge|close)|gh[[:space:]]+pr[[:space:]]+review.*(--approve|[[:space:]]-a([[:space:]]|$))|git[[:space:]]+notes.*APPROVE'; then
  echo "Review crew policy: you may comment and request changes, but you cannot approve, merge, push or rewrite branches. Leave a review note with: git notes --ref=review append -m 'REQUEST_CHANGES: ...' <branch>" >&2
  exit 2
fi
exit 0
