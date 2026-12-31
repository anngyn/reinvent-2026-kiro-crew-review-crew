---
title: "From comment to skill"
weight: 4
chapter: false
pre: "<b>4. </b>"
---

My plan said: leave the same comment twice, and the crew records it as a skill. That is not what happened. The crew applied the comment every time, auto-generation made nothing, and the skill exists because someone asked for it and approved it. All prompts below went to An's crew, in one chat, in this order. The prompt files are in [`code/prompts/`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/tree/main/code/prompts).

## 4.1 Review change 1

```bash
bash code/crew/ask.sh s1-review-pr-1 code/prompts/review-pr-1.md
```

Verdict `REQUEST_CHANGES` in 71 s for 1.02 credits. The note it left on `8c5c382` found three real problems and **not** the budget one:

> 1. Blocking: client.py catches TransportError, which is every HTTP error status. A 400, 404, 409 or 422 will never succeed on retry ...
> 2. After the last failed attempt the loop still calls sleep (backoff_s * 2**2 = 2s) and only then raises. ...
> 3. Minor: max_attempts <= 0 skips the loop and runs `raise None` ...

So the rule is not something the model brings on its own. That makes it a fair test.

## 4.2 An's comment, first time

> Review comment from An (payments owner) on pr-1-refund-retries: retries must fit within the timeout budget.

16 s, 0.45 credits. The crew agreed, did the arithmetic, and appended a second note instead of editing the first:

> On this branch the worst case is 3 x 2.0s of requests plus 0.5 + 1.0 + 2.0s of sleeps = 9.5s (7.5s once the useless last sleep is removed). ... Required change: treat timeout_s as the budget for the whole create_refund call, not per attempt. Take a deadline at the start (time.monotonic() + timeout_s; inject the clock ...). Pass each attempt only the time left ...

## 4.3 Maya pushes a fix, the crew re-reviews

[`fixup-pr-1.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/refunds-client/fixup-pr-1.sh) adds a commit that fixes the 4xx retries and the final sleep, and still gives every attempt the full timeout. The re-review (36 s) listed what was fixed and kept the budget as blocking item 1: *"Worst case is still 3 x 2.0s + 0.5 + 1.0 = 7.5s against 2s on main."*

## 4.4 An's comment, second time

Same text. 21 s. The crew didn't add a note: *"The branch has no new commit since my last review. The head is still `8499d5f`. Its note already covers this comment as blocking item 1."* That is the right call for a reviewer, and it is also the moment my plan expected a skill to appear.

## 4.5 What auto-generation did

`skills.auto_create_from_sessions` was on. When the chat went idle the gateway consolidated it and asked the model for a skill candidate. The audit log:

```text
10:30:23  dashboard_chat-2-1798712562  auto_skill_create  skipped  no_candidate_proposed
10:32:05  dashboard_chat-2-1798712562  auto_skill_create  skipped  no_candidate_proposed
```

and the gateway log:

```text
17:32:05 DEBUG kiro_crew.history: Skill detection verdict for dashboard_chat-2-1798712562: no recurring procedure
17:32:05 INFO  kiro_crew.history: Auto-skill: model proposed no skill candidate for session dashboard_chat-2-1798712562
```

This matches the [Skills docs](https://github.com/kirodotdev/KiroCrew/blob/main/src/kiro_crew/docs/skills.md) bundled with 0.15.0: a candidate needs at least `skills.auto_min_tool_calls` tool calls (5) and *"must demonstrate a procedure a future session could reuse on a different target. A long session alone does not qualify."* A comment repeated twice is a rule, not a procedure. One oddity: both events carry `source: slack`, though the chat was a dashboard chat and no Slack was connected.

What the crew did keep is memory. The consolidation wrote episodes such as *"Follow-up review on pr-1-refund-retries after An's comment on the timeout budget. Worst case is 9.5s ... Requested fix: a deadline set with time.monotonic() and an injectable clock ..."* into this crew's `memory.db`. That matters in [part 5](../5-skill-applied/).

## 4.6 Ask for the skill

```text
From An: I have left this comment twice now. Create a skill from it so every later review applies it
without being told: retries must fit within the timeout budget.
```

31 s, 0.93 credits. The crew loaded the built-in `crystallize` skill, wrote `SKILL.md` and a `.meta.json` into `skills/auto/.pending/retry-timeout-budget-review/` with a shell heredoc, and answered:

> The skill is staged, but it is not active yet. You need to approve it first. ... To make it live: open Skills → Pending review and approve it. ... For a skill that is live right away, say "create a live skill".

That last line means `skills.approval_required` protects you from skills the gateway generates, not from a skill someone asks the crew to write live. I didn't test that path.

The frontmatter says `created_at: 2026-12-31T10:40:00Z`. The file was written at 10:33:09. The model made the timestamp up, so don't use it for anything.

## 4.7 Approve it

In the dashboard: **Customize → Skills → Pending review → Approve**. The button calls `POST /api/skills/-/pending/<slug>/approve`, and the body must carry the SHA-256 of the content you reviewed. My first call without it was refused:

```text
10:34:13  api_skill_pending_approve  rejected  content_sha256_required
10:34:31  api_skill_pending_approve  ok        retry-timeout-budget-review
```

That design is good: an approval can't promote a candidate that changed after you read it. The live file is now `$KIROCREW_HOME/skills/auto/retry-timeout-budget-review/SKILL.md`.

## 4.8 The skill file

Verbatim, as approved ([raw](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/results/skill/SKILL.md)):

```markdown
---
name: auto/retry-timeout-budget-review
description: Check that retry loops in client code stay within the caller's timeout budget when reviewing a branch
triggers: review, retries, retry, backoff, timeout budget, timeout_s, client, deadline
source: auto
session_key: sess_50ccb9e6-e732-4d31-b916-8a7d6a628f8e
created_at: 2026-12-31T10:40:00Z
---

# retry-timeout-budget-review (auto-generated)

Standing rule from An (payments owner): **retries must fit within the timeout budget.** Apply it in every review of code that retries a call, without waiting to be told.

## When to use
- A branch adds or changes retry, backoff or attempt-count logic in a client, SDK wrapper or service call.
- A parameter named like `timeout`, `timeout_s`, `deadline` or `budget` exists next to the retry loop.

## Steps
1. Find what the timeout means to the caller. Read the docstring and the pre-change behavior on `main`. A parameter called "the request timeout" is a promise that one call returns within that time.
2. Compute the worst case on the branch: `max_attempts x per-attempt timeout + sum of all backoff sleeps`. Compare it with the budget. Example: 3 x 2.0 s + 0.5 s + 1.0 s = 7.5 s against 2 s.
3. If the worst case is above the budget, request changes. Ask for:
   - one deadline taken at the start of the call, from an injectable clock;
   - each attempt gets `min(per-attempt timeout, time left)`;
   - stop and raise the last error when the next sleep would pass the deadline; never sleep past the deadline;
   - a docstring that says what the timeout covers (the whole call, not one attempt).
4. Check the tests. They must use a fake clock and prove: total time (requests plus sleeps) never exceeds the budget; a timeout that uses the whole budget gets no second attempt; every call to the transport gets a timeout no larger than the time left.
5. Put this finding first in the review as blocking. Then check the usual retry points: only transient errors are retried (timeouts, 429, 5xx), no sleep after the last attempt, `max_attempts >= 1` is validated, the idempotency key is reused on money-moving calls.

## Gotchas
- A fix that only shortens the sleeps still fails. The per-attempt timeout is the larger term.
- If the author adds a separate per-attempt timeout, the original `timeout_s` must stay the total.
- Do not accept "the worst case is rare". The budget is a limit, not an average.
```

It says "auto-generated" and `source: auto`, but a person asked for it. It is better than the comment it came from: the comment is one line, the skill says how to compute the worst case, what fix to ask for, which tests prove it, and which half-fix to reject.

**My take.** _(Owner: edit freely.)_ "Leave the comment twice and it becomes a skill" is not how Kiro Crew works, and after reading the docs I think that's right: two identical comments are a rule, and auto-generation is built for procedures. The useful loop is: the crew remembers the comment, a person says "make this a skill", the crew drafts a far better file than the person would have written, and the person approves it with a hash-checked click. I'd tell a team to treat that last step as the code review of the skill.
