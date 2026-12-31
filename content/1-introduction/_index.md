---
title: "Introduction"
weight: 1
chapter: false
pre: "<b>1. </b>"
---

## The problem

An owns the payments clients. In a review of Maya's change she writes: *retries must fit within the timeout budget*. Maya fixes it. A month later another teammate's agent reviews a new client that retries the same way, and passes it, because that rule lived in An's head and in one pull request thread.

Kiro Crew is an open-source gateway around Kiro (and other agent harnesses) that adds memory, skills, schedules, hooks and an audit log. Its skills are plain `SKILL.md` files. The question this workshop answers with real runs: can a rule from one review become a skill file that a different crew applies to the next change, unprompted, while the crew stays unable to approve or merge?

## Architecture

![Two review crews, one repo](/images/1/architecture.svg)

- **Two crews, two homes.** `KIROCREW_HOME` and `KIRO_HOME` give each crew its own config, memory, skills, steering, agents and audit log. One plays An's crew, the other a teammate's. Each runs its own gateway on its own port, one at a time.
- **A local repo instead of GitHub.** `refunds-client` has `main` and two pull-request branches. The crew leaves its review as a git note (`refs/notes/review`) with a verdict of `COMMENT` or `REQUEST_CHANGES`. Connecting a crew to GitHub needs an OAuth or GitHub App grant, which I left to the owner ([BLOCKERS.md](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/BLOCKERS.md)).
- **Two limits on the crew.** A steering file says what a reviewer may do. A `PreToolUse` hook script refuses `git merge`, `git push`, rebases, branch deletion and approvals before the shell runs them.
- **The lesson as a file.** The rule ends up in `skills/auto/retry-timeout-budget-review/SKILL.md` in An's crew, then in the repo's `.kiro/skills/` for everyone else.

The two changes under review:

| Branch | What it does | Worst case vs. the documented timeout |
|---|---|---|
| `pr-1-refund-retries` | `RefundsClient.create_refund` retries 3 times with backoff | 3 × 2.0 s + 0.5 + 1.0 + 2.0 s = 9.5 s against 2 s |
| `pr-2-ledger-client` | New `LedgerClient.post_entry`, 4 retries with jitter | 5 × 1.5 s + 3.75 s + up to 0.4 s = 11.25–11.65 s against 1.5 s |

Both pass their unit tests. Neither test checks time.

## What it costs

- **AWS:** nothing. No AWS resources are created.
- **Kiro credits:** 16.3 in total: 6.81 in An's crew, 7.33 in the teammate's (both from `kirocrew usage`) and 2.17 for the plain kiro-cli control runs. 0.72 of it was background turns the gateways ran on their own, mostly memory consolidation (`_consolidate`, 8 turns, 0.43 credits). A crew review of change 2 cost 1.18–1.52 credits and took 51–96 seconds; plain kiro-cli with the same instructions cost 0.63–0.78 credits and took 20–57 seconds. A one-word reply ("ready") still cost 0.32 credits, because each new chat carries the crew's whole context.
- **Disk:** about 1 GB per crew home on first start: a 430 MB KAS engine and the 610 MB embedding model download into the home. My first attempt ran out of disk (`OSError: [Errno 28] No space left on device`), which also cost 2 audit events (see [Audit trail](../7-audit-trail/)). Check `df -h` first.

**My take.** _(Owner: edit freely.)_ The setup is cheap in money and expensive in disk and process hygiene. Two isolated homes on one laptop are the honest way to test "another person's crew", but they are two copies of everything, and my first run left about 18 kiro-cli and node processes running that had to be killed by hand. Budget the cleanup step as part of the lab, not an afterthought.
