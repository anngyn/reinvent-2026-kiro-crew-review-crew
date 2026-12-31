# reinvent-2026-kiro-crew-review-crew

A hands-on workshop on **Kiro Crew** (GA, open source): a code review crew that can comment and request changes but cannot approve or merge, a review comment that becomes a skill file, and a teammate's crew that applies that skill to the next change without being told.

**Workshop site:** https://anngyn.github.io/reinvent-2026-kiro-crew-review-crew/

Part of a series on re:Invent 2026 launches. The first one, a governed fraud-investigation agent, is in [reinvent-2026-governed-fraud-agent](https://github.com/anngyn/reinvent-2026-governed-fraud-agent).

## What I found

Run on macOS on 31 December 2026 with Kiro Crew 0.15.0, kiro-cli 3.14.0 and Claude Sonnet 5.5, in two isolated crew homes.

- **Leaving a comment twice does not make a skill.** Auto-generation logged `Skill detection verdict: no recurring procedure`, as its docs say it looks for procedures. Asking the crew to "create a skill from it" staged a good `SKILL.md`, which went live only after a hash-checked approval.
- **The rule changed the verdict, not the finding.** All 9 reviews of change 2 computed the 11–11.7 s worst case against a 1.5 s timeout. Without the rule: `COMMENT` 4 of 4. With it, from the skill or the crew's own memory: `REQUEST_CHANGES` 5 of 5.
- **Sharing through the repo works, trusted or not.** With the skill committed to `.kiro/skills/`, the teammate's crew applied it after a trust grant, and again after the grant was revoked, because it found the file with `git grep`.
- **The crew refused to merge on its own; the guard proved itself on a help command.** The `PreToolUse` hook blocked `git merge -h` and the audit log recorded `hook_blocked`.
- **The audit log records what, not who.** Requests are logged as `p_unknown`, approvals as `local-app`, and git credited every review note to the change's author. A full disk dropped 2 audit events without breaking the hash chain.

## Requirements

- macOS or Linux, Kiro Crew 0.15.0 (`kirocrew --version`), kiro-cli signed in, git, Python 3, curl
- About 2.5 GB free disk (each crew home downloads a 430 MB engine and a 610 MB embedding model)
- No AWS, GitHub or Slack account

## How to run

```bash
source code/crew/env.sh                 # An's crew: ~/wskc-review-crew, port 6791
bash code/crew/setup-crew.sh
bash code/refunds-client/make-repo.sh
bash code/crew/start-crew.sh
bash code/crew/ask.sh s1-review-pr-1 code/prompts/review-pr-1.md
# ... the remaining steps are on the site
bash code/crew/stop-crew.sh
```

For the teammate's crew use `export WSKC_ROOT=~/wskc-review-crew/teammate KIROCREW_PORT=6792` before `source code/crew/env.sh`. Run one gateway at a time.

## Layout

| Path | What |
|---|---|
| `code/crew/` | env, setup, start/stop, the PreToolUse guard, steering, `ask.sh`, `share-skill.sh`, `trust-project.sh`, `audit.py` |
| `code/refunds-client/` | the sample repo builder and the two changes under review |
| `code/baseline/` | the plain kiro-cli control run |
| `code/prompts/` | every prompt sent to a crew |
| `code/results/` | real output: the skill file, all review notes, guard transcripts, audit extracts |
| `content/` | the workshop pages (Hugo, FCJ template); build with Hugo 0.128 |
| `BLOCKERS.md` | what needs the owner's accounts |

Home-folder paths in `code/results/` are shortened to `~`.
