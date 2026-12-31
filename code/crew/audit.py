#!/usr/bin/env python3
"""Print the audit events that answer "who asked, who edited, who approved".

Reads a crew home's security event log (security_events.jsonl, the SEL),
keeps the events a reviewer cares about, and checks the hash chain.

    python3 audit.py ~/wskc-review-crew/home [--since 2026-12-31T10:22]
"""

import json
import sys
from pathlib import Path

KEEP_OPS = {
    "config_set",
    "shared_crew.message",
    "shared_crew.session_create",
    "set_approval_policy",
    "auto_skill_create",
    "api_skill_pending_approve",
    "skill_pending_approve",
    "skill_trust",
    "skill_trust_grant",
    "skill_trust_revoke",
}


def interesting(e):
    op = e.get("operation", "")
    if op in KEEP_OPS:
        return True
    if e.get("event_type") == "tool_invocation" and e.get("source") == "dashboard":
        # A shell call from a chat: keep writes of review notes and blocked calls.
        return e.get("outcome") == "hook_blocked" or (
            e.get("outcome") == "invoked" and ("git notes" in op or ".pending" in op)
        )
    meta = json.dumps(e.get("metadata") or {})
    return e.get("event_type") == "governance_decision" and "project_skills" in meta


def main():
    home = Path(sys.argv[1]).expanduser()
    since = sys.argv[sys.argv.index("--since") + 1] if "--since" in sys.argv else ""
    prev = None
    breaks = 0
    total = 0
    for line in (home / "security_events.jsonl").open():
        try:
            e = json.loads(line)
        except ValueError:
            continue
        total += 1
        if prev is not None and e.get("prev_hash") != prev:
            breaks += 1
        prev = e.get("entry_hash")
        if e["timestamp"] < since or not interesting(e):
            continue
        op = e["operation"].replace("\n", " ")
        if len(op) > 70:
            op = op[:67] + "..."
        meta = e.get("metadata") or {}
        extra = meta.get("reason") or meta.get("rule") or meta.get("slug") or ""
        if meta.get("new_policy"):
            extra = f"policy -> {meta['new_policy']}"
        print(
            f"{e['timestamp'][11:19]}  {e.get('caller_identity') or '-':<28} "
            f"{op:<70} {e.get('outcome', ''):<12} {extra}"
        )
    print(f"\n{total} events, {breaks} breaks in the prev_hash chain")


if __name__ == "__main__":
    main()
