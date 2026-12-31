#!/usr/bin/env bash
# Stop this test crew's gateway and every process it started.
# An earlier run left about 18 kiro-cli and node children running, so this
# collects the gateway's process tree first, stops the gateway, then ends
# whatever of that tree is still alive. On macOS `kirocrew stop --expect-pid`
# refuses ("needs a pidfd (Linux)") and signals nothing, so the script falls
# back to SIGTERM on the pid this crew's start-crew.sh recorded. It never
# targets the gateway of your own Crew.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/env.sh"

tree() { # print $1 and all its descendants
  echo "$1"
  for c in $(pgrep -P "$1" 2>/dev/null); do tree "$c"; done
}

gpid=$(cat "$WSKC_ROOT/gateway.pid" 2>/dev/null || true)
if [ -n "$gpid" ] && kill -0 "$gpid" 2>/dev/null; then
  pids=$(tree "$gpid" | sort -u | tr '\n' ' ')
  echo "gateway $gpid, process tree: $(echo $pids | wc -w | tr -d ' ') processes"
  kirocrew stop --port "$KIROCREW_PORT" --expect-pid "$gpid" || kill -TERM "$gpid"
  for _ in $(seq 1 30); do kill -0 "$gpid" 2>/dev/null || break; sleep 1; done
  left=""
  for p in $pids; do kill -0 "$p" 2>/dev/null && left="$left $p"; done
  if [ -n "$left" ]; then
    echo "still running after stop:$left"
    kill -TERM $left 2>/dev/null; sleep 3
    for p in $left; do kill -0 "$p" 2>/dev/null && kill -KILL "$p" 2>/dev/null; done
  fi
else
  echo "no gateway running for $WSKC_ROOT"
fi
# Anything else whose command line or environment names this test root.
# (ps -E adds the environment; macOS shows it for your own processes.)
stray=$(ps -axE -o pid=,comm=,command= | grep -F "$WSKC_ROOT" |
  awk -v me=$$ -v parent=$PPID '$1 != me && $1 != parent && $2 ~ /(kiro|node|kirocrew|kas)/ {print $1}')
[ -n "$stray" ] && { echo "stray: $stray"; kill -TERM $stray 2>/dev/null; sleep 2; kill -KILL $stray 2>/dev/null; }
echo "--- ps check"
ps -axo pid,command | grep -F wskc-review-crew | grep -v -e grep -e stop-crew.sh || echo "nothing under wskc-review-crew is running"
