---
title: "Prerequisites"
weight: 2
chapter: false
pre: "<b>2. </b>"
---

## What you need

- macOS or Linux. I used macOS on an M2 Pro.
- **Kiro Crew 0.15.0** (`kirocrew --version`) and **kiro-cli 3.14.0**, signed in. The gateway warns that kiro-cli 3.14.0 is newer than the releases its KAS tool tables were verified on (2.24.0–2.27.1); every step below still worked.
- git, Python 3, curl.
- **About 2.5 GB of free disk** for two crew homes. Each home downloads a 430 MB KAS engine and the 610 MB embedding model on first start.
- No AWS account, no GitHub connection.

## Keep the test crews away from your own Crew

Every `kirocrew` command reads `KIROCREW_HOME` (default `~/.kiro/crew`) and the dashboard port (default 5476). Run one without them and you are talking to your own Crew. [`env.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/crew/env.sh) sets everything from one variable, `WSKC_ROOT`:

```bash
git clone https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew
cd reinvent-2026-kiro-crew-review-crew
source code/crew/env.sh            # An's crew: ~/wskc-review-crew, port 6791
# for the teammate's crew, in its own shell:
# export WSKC_ROOT=~/wskc-review-crew/teammate KIROCREW_PORT=6792; source code/crew/env.sh
```

`KIRO_HOME` matters as much as `KIROCREW_HOME`: steering, agents and kiro-cli settings live under it. Three things I saw that the docs don't warn about:

1. **A fresh home imports from your other agents.** The audit log of An's crew shows an onboarding scan at 10:18:21 and an apply at 10:18:45 (caller `local-startup`) that copied 11 Claude Code instructions, 4 Claude Code memories, 13 Claude Code and Codex skills, and MCP server entries into the new home. The 4 memories were personal notes unrelated to this lab. The teammate home only scanned. When the dashboard offers an import for a test home, decline it, and delete the test homes when you finish.
2. **The gateway logs `dropping spec env key 'KIROCREW_HOME'`** dozens of times. It is harmless here: the crew's shell still saw `KIROCREW_HOME=~/wskc-review-crew/home` when the model echoed it.
3. **Only one test gateway at a time**, and stop it with [`stop-crew.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/crew/stop-crew.sh), covered in [Clean up](../9-clean-up/).

## Set up a crew

[`setup-crew.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/crew/setup-crew.sh) installs the guard script and the steering file, turns on skill generation from sessions (off by default), keeps approval of generated skills on, and adds the guard as a `PreToolUse` hook. `kirocrew config set agent.kiro_hooks` answers "Unknown key", so the script writes that key into the home's `config.json` before the gateway starts. Output on the teammate's home:

```text
✅ skills.auto_create_from_sessions = true
✅ skills.approval_required = true
skills.auto_create_from_sessions = True
skills.approval_required = True
skills.auto_min_tool_calls = 5
agent.kiro_hooks = {
  "preToolUse": [
    {
      "matcher": "*",
      "command": "~/wskc-review-crew/teammate/bin/review-guard.sh"
    }
  ]
}
```

## Build the sample repo

[`make-repo.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/refunds-client/make-repo.sh) builds `refunds-client` with `main` and the two change branches, authored by "Maya", and runs each branch's tests:

```text
$ bash code/refunds-client/make-repo.sh
* 047dba0 Retry refunds on transient failures
| * 391b557 Add ledger client with timeout retries
|/
* 3676c11 Refunds client: create_refund with idempotency key
pr-1-refund-retries: OK
pr-2-ledger-client: OK
```

Run it once per crew (`$WSKC_ROOT/refunds-client`). Commit hashes differ between runs. Then start the crew's gateway:

```bash
bash code/crew/start-crew.sh
# gateway pid 19109, port 6792, home ~/wskc-review-crew/teammate/home
# dashboard answering on http://127.0.0.1:6792/
```

Every prompt in this workshop goes through [`ask.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/crew/ask.sh): one headless chat (`kirocrew chat --headless --json`), the repo as the chat's project, `--approval-mode trust` so tool calls don't wait for a click, and a 3-credit cap per prompt. The guard still runs before every tool call.

**My take.** _(Owner: edit freely.)_ `KIROCREW_HOME` isolates Kiro Crew's own files well, but "isolated" stops at your other agents: a new home scanned my Claude Code and Codex settings 11 seconds after it started. For a team trial on shared laptops, I'd run each test crew under its own OS user or in a container, not just its own home folder.
