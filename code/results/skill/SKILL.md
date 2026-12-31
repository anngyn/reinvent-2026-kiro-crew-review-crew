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
