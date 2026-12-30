# reinvent-2026-kiro-crew-review-crew

**Status: work in progress.** Nothing here has been run yet. Code and results will be added as each step is tested in a sandbox account.

Part of a series on re:Invent 2026 launches. The first one, a governed fraud-investigation agent built on Athena DuckDB, IAM agent identity, Aurora branching, and AWS Greenlight, is in [reinvent-2026-governed-fraud-agent](https://github.com/anngyn/reinvent-2026-governed-fraud-agent).

## Launch

Shared Kiro Crew (GA, open source)

## Problem

One developer teaches their agent a rule, such as retrying only on timeouts within the remaining budget, and a teammate's agent never learns it. Kiro Crew is a shared workspace where a lesson from a review becomes a skill file the whole team's crew applies.

## Plan

1. Set up a code review crew that can comment and request changes but cannot approve or merge.
2. Leave the same review comment twice and check that the crew records it as a skill and applies it to the next pull request unprompted.
3. Check the audit trail: every request, edit, and approval logged against the person who made it.

## Notes

- Region, cost, and anything that did not work as documented will be recorded here once it has been run.
- Account IDs and other identifiers are replaced with placeholders before anything is committed.
