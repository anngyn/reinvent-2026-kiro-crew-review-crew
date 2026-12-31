---
title: "Production checklist"
weight: 8
chapter: false
pre: "<b>8. </b>"
---

Each item comes from something I saw in the runs.

- **Put the real limit in the Git host.** The crew's token can comment and request changes, has no merge or approve right, and branch protection requires a human approval. Steering and the `PreToolUse` guard are the second and third layers.
- **Keep the guard short and test it without the crew.** Pipe tool-call JSON into it and check exit codes (part 3.2). Expect false positives such as `git merge -h`.
- **Review in a worktree only.** Two reviews ran `git checkout` in the user's own working tree. Tell the crew to use `git worktree add --detach` in a scratch folder, and consider blocking `checkout` and `switch` elsewhere.
- **Give the crew its own git identity.** Otherwise its notes and commits carry the repo's configured user, which in my run was the change's author.
- **Don't wait for a skill to appear on its own.** Auto-generation looks for reusable procedures. A reviewer's rule becomes a skill when a person asks the crew to write one.
- **Review skills like code.** Approve generated skills with the hash-checked button, and send shared skills through a pull request to `<repo>/.kiro/skills/`. Make the frontmatter `name:` match the folder name.
- **Treat repository text as input the agent will read.** Project-skill trust controls what Kiro Crew loads, not what the agent finds with `git grep`. An untrusted repo's `SKILL.md` still steered a review in run G.
- **Know what each crew remembers.** One crew's memory carried An's rule without any skill. A new home also imported Claude Code memories and instructions and injected them into every chat as `lessons`. Decline imports for review crews.
- **Watch the audit log's health, not just its chain.** Alert on `SEL append failed` in the gateway log and keep disk free; a lost event leaves the hash chain unbroken.
- **Expect exit code 3 from headless runs.** A crew that refuses and offers options ends with `status: asked`.
- **Stop test gateways completely.** Collect the gateway's process tree before stopping it, and check `ps` afterwards.
