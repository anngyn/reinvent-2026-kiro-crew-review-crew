---
title: "Clean up"
weight: 9
chapter: false
pre: "<b>9. </b>"
---

## Stop the gateway and everything it started

My first run left its two gateways and about 18 kiro-cli and node processes running, and they had to be killed by hand. [`stop-crew.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/crew/stop-crew.sh) collects the gateway's process tree first, stops the gateway, ends whatever of the tree is left, and checks `ps`:

```text
$ export WSKC_ROOT=~/wskc-review-crew/teammate KIROCREW_PORT=6792
$ bash code/crew/stop-crew.sh
gateway 19109, process tree: 19 processes
❌ --expect-pid needs a pidfd (Linux) to pin the process it stops. Not signalling anything.
--- ps check
nothing under wskc-review-crew is running
```

`kirocrew stop --port 6792 --expect-pid 19109` refuses on macOS, so the script falls back to `SIGTERM` on the recorded pid. That brought down all 19 processes; none needed a second signal. Check it yourself:

```bash
ps -axo pid,command | grep wskc-review-crew | grep -v grep || echo "nothing running"
lsof -nP -iTCP:6791 -iTCP:6792 -sTCP:LISTEN || echo "ports free"
```

Never use `kirocrew stop` without `--port` here: with no `KIROCREW_PORT` it targets your own Crew on 5476.

## Remove the test homes

The homes hold copies of whatever the onboarding import took from your other agents, plus about 1 GB of engine and model files each:

```bash
du -sh ~/wskc-review-crew        # 1.7 GB after my run
rm -rf ~/wskc-review-crew
```

Nothing was created in AWS, GitHub or any other account, so there is nothing else to delete.
