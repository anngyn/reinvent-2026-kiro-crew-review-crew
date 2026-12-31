#!/usr/bin/env bash
# Start the wskc review crew's gateway in the background on $KIROCREW_PORT.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/env.sh"

nohup kirocrew gateway >"$WSKC_ROOT/gateway.out" 2>&1 &
echo $! >"$WSKC_ROOT/gateway.pid"
echo "gateway pid $(cat "$WSKC_ROOT/gateway.pid"), port $KIROCREW_PORT, home $KIROCREW_HOME"
for _ in $(seq 1 60); do
  if curl -fsS -o /dev/null "http://127.0.0.1:$KIROCREW_PORT/" 2>/dev/null; then
    echo "dashboard answering on http://127.0.0.1:$KIROCREW_PORT/"
    exit 0
  fi
  sleep 2
done
echo "gateway did not answer within 120 s; see $WSKC_ROOT/gateway.out" >&2
exit 1
