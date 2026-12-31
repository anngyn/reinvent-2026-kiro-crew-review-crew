---
title: "The teammate's crew"
weight: 6
chapter: false
pre: "<b>6. </b>"
---

The teammate's crew has its own home (`WSKC_ROOT=~/wskc-review-crew/teammate`, port 6792), the same steering and guard, its own copy of the repo, and an empty memory. It never saw An's comment. Kiro Crew has no "team skills" switch, so the question is which way of handing it a file works.

```bash
export WSKC_ROOT=~/wskc-review-crew/teammate KIROCREW_PORT=6792
source code/crew/env.sh && bash code/crew/start-crew.sh
```

## 6.1 Without the skill (run D)

93 s, 1.40 credits, `COMMENT`. It found the same 11 s worst case and called it *"worth a look before merge, none is a hard blocker"*. It also found something none of the other eight runs mentioned: `transport.post_json` maps only `socket.timeout` and `TimeoutError` to `TransportTimeout`, so a timeout while connecting surfaces as `URLError` and would not be retried at all.

## 6.2 Copy the file into its skills folder (run E)

The simplest route: copy `SKILL.md` into the teammate home's `skills/auto/retry-timeout-budget-review/`. The crew read the file with its file tool on its own and wrote `REQUEST_CHANGES` (96 s, 1.18 credits), with the skill's fix list and its Gotchas line: *"Shortening only the sleeps is not enough: the per-attempt timeout is the larger term."*

It works, and it does not scale: every teammate copies a file by hand and nobody knows which version they have.

## 6.3 Commit it to the repo as a project skill (run F)

Kiro Crew also loads skills from `<project>/.kiro/skills/`, but only for a project directory the owner has trusted. I removed the copied file from the teammate's home and committed An's approved file to the repo with [`share-skill.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/crew/share-skill.sh):

```text
$ bash code/crew/share-skill.sh ~/wskc-review-crew/home/skills/auto/retry-timeout-budget-review/SKILL.md \
    ~/wskc-review-crew/teammate/refunds-client
e13190c Share review skill: retry-timeout-budget-review
 .kiro/skills/retry-timeout-budget-review/SKILL.md | 32 +++++++++++++++++++++++
 1 file changed, 32 insertions(+)
$ cmp ~/wskc-review-crew/home/skills/auto/retry-timeout-budget-review/SKILL.md \
    ~/wskc-review-crew/teammate/refunds-client/.kiro/skills/retry-timeout-budget-review/SKILL.md && echo identical
identical
```

`skills.project_skills_enabled` was already `True` by default. Until trust is granted, the audit log refuses the project skill for each new chat:

```text
11:44:03  skills  denied  project skills withheld: no grant, or the feature is off
```

Trust is granted from the dashboard, and only to the project of the chat asking. [`trust-project.sh`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/crew/trust-project.sh) makes the same two calls the dialog makes: `GET /api/skills/-/trust` for the canonical `project_key`, then `POST` it back as `expected_key`. You need a chat whose project is the repo first, so I opened one with a one-word prompt (`hello.md`, `--keep-open`, 26 s, 0.32 credits):

```text
$ bash code/crew/trust-project.sh chat-4-1798717443
before: {'project': '~/wskc-review-crew/teammate/refunds-client', 'trusted': False}
after:  {'project': '~/wskc-review-crew/teammate/refunds-client', 'trusted': True}
```

My first try returned `403 {"error": "Token required"}`: the sign-in link redirects to `localhost`, so its cookie is never sent to `127.0.0.1`. The script uses `localhost`. The audit log then shows:

```text
11:44:53  local-app          skill_trust_grant  allowed
11:44:53  chat-4-1798717443  skill_trust        allowed  operator granted project-skills trust for this directory
11:44:58  -                  skills             allowed  project skills admitted for a granted directory
```

The review in the next new chat: `REQUEST_CHANGES` in 82 s for 1.52 credits, budget first, the same fix list, and *"Shortening the sleeps would not fix it; the per-attempt term is the larger one."* The skill index the crew got at session start grew from 3,676 to 3,724 tokens: that is the skill's entry.

One rough edge: the index lists the skill by its frontmatter name, `auto/retry-timeout-budget-review`. The crew's first `skill_search` read with that key failed with *"the exact key `auto/retry-timeout-budget-review` is outside this agent's scope"*; a search found it under the key `retry-timeout-budget-review`, the folder name. If you share a skill this way, make `name:` match the folder.

## 6.4 Revoke trust and review again (run G)

Is trust the gate? I revoked it (`trust-project.sh <slot> revoke`), cleared the note and ran the same prompt in a new chat. The skill index went back to 3,676 tokens, so Kiro Crew withheld the skill. The verdict was still `REQUEST_CHANGES` (76 s, 1.31 credits), with the Gotchas line. The tool calls show why:

```text
git ls-tree -r --name-only pr-2-ledger-client; cat refunds_client/transport.py; ls;
  git grep -n -i "timeout\|retry\|ledger" main -- . ':!tests' | head -40; ...
git reflog -3; git branch --show-current; cat .kiro/skills/retry-timeout-budget-review/SKILL.md; ...
git checkout -q main && git branch --show-current && cat .kiro/skills/retry-timeout-budget-review/SKILL.md
```

Its `git grep` for "timeout" matched the skill file on `main`, and it read the file with `cat`. Trust decides what Kiro Crew loads into the context. It does not hide a file from an agent that reads the repo.

## 6.5 What this means for sharing

| Route | Applied in my run | Who controls it | Catch |
|---|---|---|---|
| Copy into each crew's skills folder | yes (E) | each teammate | manual, versions drift |
| Commit to `<repo>/.kiro/skills/` and trust the repo | yes (F) | code review of the commit, plus each teammate's trust grant | `name:` must match the folder |
| Same file, repo not trusted | yes (G) | nobody | the agent read it as an ordinary file |
| Import from a GitHub repo (Customize → Skills → Add Skill) | not tested | the person importing | per the docs: public repos only, a pinned copy with no refresh |

**My take.** _(Owner: edit freely.)_ Committing the skill to the repo is the route I'd use: the skill gets a pull request and a reviewer, travels with the code it is about, and every teammate's crew picks it up. Run G is the finding I didn't expect, and it cuts both ways. It means sharing works even for teammates who never click trust. It also means the trust gate is not a security boundary for repository text: a cloned repo with a hostile `SKILL.md` can still steer an agent that greps it. Review `.kiro/skills/` changes like code, because the agents will read them either way.
