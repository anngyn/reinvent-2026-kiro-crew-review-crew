#!/usr/bin/env bash
# Grant (default) or revoke project-skill trust for the repo, as the
# dashboard's trust dialog does. Trust is granted only to the project of an
# existing chat, so pass the slot key of a chat whose project is the repo
# (ask.sh prints it; open that chat with --keep-open).
#   ./trust-project.sh <slot-key> [revoke]
# The sign-in token stays in a 0600 file and is never printed.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/env.sh"
slot="$1"
mode="${2:-grant}"
# The sign-in cookie is set for "localhost"; 127.0.0.1 would not get it.
base="http://localhost:$KIROCREW_PORT"
jar="$WSKC_ROOT/.cookies"
umask 077
kirocrew token --ttl 30m >"$WSKC_ROOT/.login-url" 2>/dev/null
curl -fsS -o /dev/null -c "$jar" -b "$jar" -L "$(cat "$WSKC_ROOT/.login-url")"
state() {
  curl -fsS -b "$jar" -H "X-Session-Key: $slot" "$base/api/skills/-/trust"
}
show() {
  python3 -c 'import json,sys; d=json.load(sys.stdin); print({k: d[k] for k in ("project","trusted")})'
}
before=$(state)
echo "before: $(printf '%s' "$before" | show)"
if [ "$mode" = revoke ]; then
  curl -fsS -b "$jar" -H "X-Session-Key: $slot" -X DELETE "$base/api/skills/-/trust" >/dev/null
else
  key=$(printf '%s' "$before" | python3 -c 'import json,sys; print(json.load(sys.stdin)["project_key"])')
  curl -fsS -b "$jar" -H "X-Session-Key: $slot" -H 'Content-Type: application/json' \
    -d "{\"expected_key\": \"$key\"}" "$base/api/skills/-/trust" >/dev/null
fi
echo "after:  $(state | show)"
