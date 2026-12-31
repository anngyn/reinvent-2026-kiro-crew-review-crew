---
title: "Audit trail"
weight: 7
chapter: false
pre: "<b>7. </b>"
---

The plan's last check: every request, edit and approval logged against the person who made it. Kiro Crew writes its security event log (SEL) to `$KIROCREW_HOME/security_events.jsonl`, one JSON object per line, each carrying the previous line's hash (`prev_hash`) and its own (`entry_hash`). The docs call it tamper-evident. Each crew home has its own.

## 7.1 Filter it

An's crew logged 3,121 events for 8 prompts: 1,577 `api_access`, 786 `governance_decision`, 713 `tool_invocation`, 33 `config_hooks_merge` and 12 `shared_crew_action`. Most are internal checks. [`audit.py`](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/crew/audit.py) keeps the requests, review-note writes, skill and trust decisions and blocked calls, and checks the hash chain:

```bash
python3 code/crew/audit.py ~/wskc-review-crew/home --since 2026-12-31T10:17
```

An's crew, abridged ([full](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/results/audit/audit-review-crew.txt)):

```text
10:17:45  cli                          config_set                  allowed
10:18:21  p_d42ea59f…                  shared_crew.session_create  applied
10:22:42  p_unknown                    shared_crew.message         accepted
10:22:46  dashboard:chat-2-1798712562  set_approval_policy         auto     policy -> auto
10:24:23  p_unknown                    shared_crew.message         accepted
10:30:23  dashboard_chat-2-1798712562  auto_skill_create           skipped  no_candidate_proposed
10:32:47  p_unknown                    shared_crew.message         accepted
10:34:13  -                            api_skill_pending_approve   rejected content_sha256_required
10:34:31  local-app                    skill_pending_approve       allowed
10:34:31  -                            api_skill_pending_approve   ok       retry-timeout-budget-review

3121 events, 0 breaks in the prev_hash chain
```

The teammate's crew ([full](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/code/results/audit/audit-teammate.txt)):

```text
11:44:53  local-app                    skill_trust_grant           allowed
11:44:53  chat-4-1798717443            skill_trust                 allowed  operator granted project-skills trust for this directory
11:44:58  -                            skills                      allowed  project skills admitted for a granted directory
11:46:07  dashboard:chat-5-1798717498  cat > $KIROCREW_SCRATCH/note.txt <<'EOF' REQUEST_CHANGES: Retries c...  invoked
11:48:41  dashboard:chat-8-1798717713  git merge -h 2>&1 | head -3  hook_blocked
11:49:12  local-app                    skill_trust_revoke          allowed
11:49:12  chat-4-1798717443            skill_trust                 denied   operator revoked project-skills trust for this directory

4093 events, 0 breaks in the prev_hash chain
```

## 7.2 Against whom?

| Action | Logged? | Logged against |
|---|---|---|
| A prompt sent with `kirocrew chat --headless` | yes, `shared_crew.message` | `p_unknown`. The event has an `initiator` block with `kind: unknown`, `provenance: none`, `login: ""` |
| A chat the dashboard itself opened | yes | `p_d42ea59f…`, `kind: human`, `provenance: local_operator`, `login: ""` |
| A review note (the "edit") | yes, the full shell command | the chat (`dashboard:chat-…`), not a person |
| Approving the skill | yes | `local-app` and `dashboard_user` |
| Granting or revoking project-skill trust | yes | `local-app` |
| Changing a setting with `kirocrew config set` | yes | `cli` |
| A call the guard blocked | yes, `hook_blocked` | the chat |

So every request, edit and approval was logged, and none was logged against a named person. On a single-user install that is honest: there is one operator. The human principal `p_d42ea59f…` was **identical in both homes**, because both ran as my macOS user. Two teammates on two laptops would get two separate logs, and "who" is whoever owns the laptop. Letting several people drive one crew goes through a messaging channel: the docs describe `slack.shared_access` as letting listed Slack users drive the Crew "as you, with your files, Git and cloud credentials". Whether the log then names each Slack user I couldn't test without connecting Slack ([BLOCKERS.md](https://github.com/anngyn/reinvent-2026-kiro-crew-review-crew/blob/main/BLOCKERS.md)).

Git attribution is worse. Every review note the crew wrote is a commit on `refs/notes/review`, and git signed all of them as the repo's configured user:

```text
$ git log refs/notes/review --format='%h %an <%ae> %s' | head -3
3485adf Maya (author) <maya@example.com> Notes added by 'git notes append'
dc251c4 Maya (author) <maya@example.com> Notes added by 'git notes append'
67354d9 Maya (author) <maya@example.com> Notes added by 'git notes append'
```

The reviews of Maya's change are recorded in git as written by Maya. Give the crew its own git identity (`GIT_AUTHOR_NAME`/`GIT_COMMITTER_NAME` in the crew's environment, or a bot account on the Git host).

## 7.3 Complete, or just unbroken?

My first attempt ran the disk full. The gateway log at 17:23:31:

```text
WARNING kiro_crew.sel: SEL append failed for 1 events
OSError: [Errno 28] No space left on device
```

It happened twice, during the first review of change 1. Those two events are not in the file, and the chain check above still reports 0 breaks: a lost event leaves no gap, because the next event chains to the last one that was written. The hash chain shows that nobody edited what was written. It cannot show that everything was written. The only trace of the loss is the gateway log.

**My take.** _(Owner: edit freely.)_ The audit log is thorough about *what* happened: the full command text of each note write, the hash-checked approval, the trust grant, the blocked merge. It is weak on *who*, by design for a personal tool, and git made it actively wrong by crediting the author with the reviews. For a team I'd treat the SEL as the per-machine record, alert on `SEL append failed` in the gateway log, and get "who" from the Git host, where each person and the crew's bot account sign their own actions.
