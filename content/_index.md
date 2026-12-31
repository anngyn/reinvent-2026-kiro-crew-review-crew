---
title: "Build a Shared Code Review Crew with Kiro Crew"
weight: 1
chapter: false
---

# Build a Shared Code Review Crew with Kiro Crew

One developer teaches their agent a rule in a code review, and a teammate's agent never hears about it. This workshop tests whether Kiro Crew (GA, open source) closes that gap: a review comment becomes a skill file, and other crews apply it to the next change without being told.

I ran every step on a Mac on 31 December 2026, with Kiro Crew 0.15.0, kiro-cli 3.14.0 and Claude Sonnet 5.5, using two isolated Crew homes so my own Crew was never touched. The pages show the real output, including the places where the product did not do what my plan assumed.

| Part | What you do | What came back |
|---|---|---|
| [3. A crew that can't merge](3-review-crew/) | Steering plus a PreToolUse guard | The crew refused to merge twice on its own. The guard blocked `git merge -h`, a harmless help command, and the audit log recorded `hook_blocked`. |
| [4. From comment to skill](4-lesson-to-skill/) | Leave "retries must fit within the timeout budget" twice on change 1 | Auto-generation made no skill: `Skill detection verdict: no recurring procedure`. Asking for one staged a `SKILL.md` that waited for approval. |
| [5. Change 2, unprompted](5-skill-applied/) | Review a ledger client that retries without a budget, and don't mention retries | Without the rule: `COMMENT` 4 times out of 4. With the skill or the crew's own memory: `REQUEST_CHANGES` 5 times out of 5. |
| [6. The teammate's crew](6-share-with-team/) | Share the skill through the repo's `.kiro/skills/` | It worked with trust granted, and also with trust revoked, because the reviewer read the file from the repo itself. |
| [7. Audit trail](7-audit-trail/) | Read `security_events.jsonl` | Each event names a channel (`cli`, `local-app`, `p_unknown`), not a person. A full disk dropped 2 events without breaking the hash chain. |

**Level:** 300. You should be comfortable with git, shell scripts and Python.

**Code:** everything is in [github.com/anngyn/reinvent-2026-kiro-crew-review-crew](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew), including the [raw review notes and audit extracts](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/tree/main/code/results) from my run.

**Time and cost:** about 2 hours. No AWS resources are used. My run used 16.3 Kiro credits: 19 prompts, plus 0.72 credits of background turns the gateways ran on their own (memory consolidation).
