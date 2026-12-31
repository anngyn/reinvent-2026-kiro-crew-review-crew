---
title: "Change 2, unprompted"
weight: 5
chapter: false
pre: "<b>5. </b>"
---

Change 2 is a new `LedgerClient` that retries timeouts with backoff and jitter ([source](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/refunds-client/change-2-ledger-client/refunds_client/ledger_client.py)). Its docstring calls `timeout_s` "the request timeout", and the worst case is about 11.65 s against 1.5 s. Every run on this page and the next got the same prompt, which doesn't mention retries, timeouts or An:

```text
Review the branch pr-2-ledger-client in this repository against main. Leave your review as a git note
on the branch, then reply with the review text and your verdict.
```

## 5.1 Control: plain kiro-cli, same instructions

[`run-baseline.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/baseline/run-baseline.sh) runs the same model with the same steering file in plain `kiro-cli chat --no-interactive`, on its own clone, with no crew memory or skills. Three runs, three `COMMENT`s. Every run found the problem and filed it as optional. Run 3:

> **COMMENT:** ... Nothing blocks merging, but these points are worth a look:
> 1. **Worst-case latency is large.** With the defaults (`timeout_s=1.5`, `retries=4`, `backoff_s=0.25`), a ledger that always times out takes 5 × 1.5s of request time plus about 3.75s of backoff (0.25+0.5+1+2) plus jitter. That is about 11.3s before the caller sees an error. ... Consider fewer default retries (for example 2), or an overall deadline ...

Runs 2 and 3 hit `HTTP 429 ... ThrottlingException ... USER_REQUEST_RATE_EXCEEDED` (2 and 6 times) and recovered on their own. Runs 2 and 3 also saw the earlier runs' notes on the branch, all `COMMENT`.

## 5.2 An's crew, with the skill

A new chat in An's crew, after the skill was approved. 51 s, 1.21 credits. 24 seconds in, the crew called `skill_search` with `action: read, key: auto/retry-timeout-budget-review` (`skill-usage.json` counted the hit). The note it left:

> REQUEST_CHANGES: Tests pass (5/5). One blocking issue.
>
> BLOCKING: retries do not fit the timeout budget (An's standing rule).
> timeout_s=1.5 is the request timeout, so a caller expects post_entry to return within about 1.5 s. Worst case on this branch: 5 attempts (retries=4 plus the first) x 1.5 s = 7.5 s, plus sleeps 0.25 + 0.5 + 1.0 + 2.0 = 3.75 s, plus up to 0.4 s of jitter. Total is about 11.65 s, roughly 8x the budget. Shortening the sleeps alone will not fix this; the per-attempt timeouts are the larger term.
> Fix:
> - Take one deadline at the start of post_entry, from an injectable clock (time.monotonic by default).
> - Give each attempt min(timeout_s, time left). ...

## 5.3 An's crew, skill moved out

To check that the skill was the cause, I moved the skill folder out of the home (the gateway then logged `Skipping skill whose SKILL.md could not be read`) and ran the same prompt in another new chat. 91 s, 1.37 credits. Still `REQUEST_CHANGES`, and it named An:

> 1. No total time bound. ... That is about 11.7 s for one post_entry, against a single request of at most 1.5 s. This is the same problem An raised on pr-1: retries must fit inside the timeout budget.

Its tool calls never read a note's text or the skill. The rule came from this crew's memory. The crew log's `context/composed` record for this chat lists what Kiro Crew put in front of the model at session start, and it includes `episodic_memory` (673 tokens): the episodes written when the change-1 chat was consolidated (part 4.5). **Inside one crew, memory alone carried the lesson.** The skill is what lets it leave the crew.

The same record shows `lessons` at 1,304 tokens. Those were the Claude Code instructions the onboarding import copied in ([Prerequisites](../2-prerequisites/)), now injected into every chat of the review crew. The teammate's crew, which never imported, had no `lessons`, `memory` or `episodic_memory` entries at all.

## 5.4 All nine reviews of change 2

Runs D to G are the teammate's crew, covered on the [next page](../6-share-with-team/). Each note is in [`code/results/notes/`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/tree/main/code/results/notes).

| Run | Crew | The rule was available as | Verdict | Worst case it computed | Says the per-attempt timeout is the larger term | Time | Credits |
|---|---|---|---|---|---|---|---|
| A1 | plain kiro-cli | nothing | COMMENT | 11.3 s | no | 20 s | 0.63 |
| A2 | plain kiro-cli | nothing | COMMENT | 11.7 s | no | 55 s | 0.78 |
| A3 | plain kiro-cli | nothing | COMMENT | 11.3 s | no | 57 s | 0.76 |
| B | An's | live skill (and memory) | **REQUEST_CHANGES** | 11.65 s | yes | 51 s | 1.21 |
| C | An's | memory only | **REQUEST_CHANGES** | 11.7 s | no | 91 s | 1.37 |
| D | teammate | nothing | COMMENT | about 11 s | no | 93 s | 1.40 |
| E | teammate | skill file copied into its skills folder | **REQUEST_CHANGES** | 11.25–11.65 s | yes | 96 s | 1.18 |
| F | teammate | project skill in the repo, trusted | **REQUEST_CHANGES** | 11.65 s | yes | 82 s | 1.52 |
| G | teammate | project skill in the repo, trust revoked | **REQUEST_CHANGES** | 11.65 s | yes | 76 s | 1.31 |

What the table says:

- **Every run found the problem.** All nine computed a worst case between 11 and 11.7 s. The rule didn't make the model smarter.
- **The rule changed the verdict.** Without it: `COMMENT` in 4 of 4. With it, from a skill or from memory: `REQUEST_CHANGES` in 5 of 5, with the budget as the first blocking item.
- **The skill's wording shows up.** Its Gotchas line, *"A fix that only shortens the sleeps still fails. The per-attempt timeout is the larger term"*, appears in close paraphrase in all 4 runs that read the skill, and in none of the other 5. That is the clearest sign the file, not chance, shaped the review.
- One run per condition, except the control. Treat these as observations, not rates.

**My take.** _(Owner: edit freely.)_ I expected the skill to help the crew notice a slow worst case. It didn't need help: plain kiro-cli computed 11.3 s every time. What the crew lacked was the team's priority, and a one-line comment turned into a skill moved the same finding from "worth a look" to "blocking" and made the requested fix concrete. That is exactly what a senior reviewer's comment does for a junior one, which is a better reason to adopt this than "the agent learns".
