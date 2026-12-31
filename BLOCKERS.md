# Blockers

Steps I did not do because they need the owner's accounts or consent. Everything else in the workshop ran locally.

## 1. Reviews on real GitHub pull requests

**What it needs:** GitHub credentials for the crew (a `gh auth login`, a fine-grained token, a GitHub App or an OAuth grant).

**Why I stopped:** connecting an account is the owner's decision. The workshop uses a local repo and git notes (`refs/notes/review`) as the review channel instead.

**What the owner would do:** create a bot account or a fine-grained token for the crew, then test that it can comment and submit "Request changes" reviews but cannot approve or merge (for example Pull requests: read and write, Contents: read only, plus branch protection that requires a human approval). This is the layer I recommend as the real limit in part 3; I did not verify which token permissions achieve it.

## 2. Several people on one crew

**What it needs:** a messaging channel connection, for example Slack with `slack.shared_access.enabled` and the teammates' Slack user IDs.

**Why I stopped:** connecting Slack is an external account. I tested two separate crew homes on one machine instead.

**Open question for the owner:** with shared access on, does `security_events.jsonl` name each Slack user in the `initiator` block? In my local runs every headless request was `p_unknown` and every approval `local-app`.

## AWS

No AWS resources were created, so nothing needs deleting.
