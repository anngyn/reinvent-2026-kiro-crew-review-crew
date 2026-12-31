#!/usr/bin/env bash
# One-time setup of the wskc review crew: a separate Kiro Crew instance.
# Touches only $WSKC_ROOT (default ~/wskc-review-crew).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/env.sh"

mkdir -p "$KIROCREW_HOME" "$KIRO_HOME/steering" "$WSKC_ROOT/bin"
install -m 755 "$HERE/review-guard.sh" "$WSKC_ROOT/bin/review-guard.sh"
install -m 644 "$HERE/steering/review-crew.md" "$KIRO_HOME/steering/review-crew.md"

kc() { kirocrew config "$@" 2>/dev/null; }

# Lessons from sessions may become skill files (off by default).
kc set skills.auto_create_from_sessions true
# Keep the default: a generated skill waits for a person to approve it.
kc set skills.approval_required true
# The guard runs before every tool call of this crew's sessions.
# `kirocrew config set agent.kiro_hooks` answers "Unknown key", so write the
# key into this crew's own config.json before its gateway starts.
python3 - "$KIROCREW_HOME/config.json" "$WSKC_ROOT/bin/review-guard.sh" <<'EOF'
import json, sys
path, guard = sys.argv[1], sys.argv[2]
data = json.load(open(path))
data.setdefault("agent", {})["kiro_hooks"] = {
    "preToolUse": [{"matcher": "*", "command": guard}]
}
json.dump(data, open(path, "w"), indent=2)
EOF

for k in skills.auto_create_from_sessions skills.approval_required skills.auto_min_tool_calls agent.kiro_hooks; do
  printf '%s = %s\n' "$k" "$(kc get "$k")"
done
