#!/usr/bin/env bash
# Send one prompt file to the review crew as a new headless chat on its own
# gateway, with the repo as the chat's project, and save the result.
#   ./ask.sh <name> <prompt-file> [extra kirocrew chat args...]
# Writes $WSKC_ROOT/runs/<name>.json (result) and <name>.err (progress).
# --approval-mode trust auto-approves this chat's tool calls (audited); the
# PreToolUse guard still runs before every one of them.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/env.sh"
name="$1"
prompt="$2"
shift 2
mkdir -p "$WSKC_ROOT/runs"
kirocrew chat --headless --json --approval-mode trust \
  --cwd "$WSKC_REPO" --model "$WSKC_MODEL" --timeout 900 --budget 3 \
  --message-file "$prompt" "$@" \
  >"$WSKC_ROOT/runs/$name.json" 2>"$WSKC_ROOT/runs/$name.err" || true
python3 - "$WSKC_ROOT/runs/$name.json" <<'EOF'
import json, sys
r = json.load(open(sys.argv[1]))
print({k: r.get(k) for k in ("status", "wall_s", "credits", "slot", "approval_mode", "error")})
EOF
