# Source this in every shell: `source code/crew/env.sh`
# A separate Kiro Crew instance for the review crew. KIROCREW_HOME and
# KIRO_HOME keep its config, memory, skills, agents and steering apart from
# your own Crew; KIROCREW_PORT lets it run beside your own gateway.
export WSKC_ROOT="${WSKC_ROOT:-$HOME/wskc-review-crew}"
export KIROCREW_HOME="$WSKC_ROOT/home"
export KIRO_HOME="$WSKC_ROOT/kiro"
export KIROCREW_PORT="${KIROCREW_PORT:-6791}"
export WSKC_REPO="$WSKC_ROOT/refunds-client"
export WSKC_MODEL="${WSKC_MODEL:-claude-sonnet-5.5}"

# Opt-in: WSKC_REUSE_EMBED_MODEL=1 reuses (read-only) the embedding model your
# own Crew already downloaded (about 610 MB) instead of downloading a second
# copy into this home. Off by default so the test crew reads nothing of yours.
unset KIROCREW_EMBED_MODEL_PATH
if [ "${WSKC_REUSE_EMBED_MODEL:-0}" = 1 ] &&
  [ -f "$HOME/.kiro/crew/models/qwen3-embedding-0.6b.gguf" ]; then
  export KIROCREW_EMBED_MODEL_PATH="$HOME/.kiro/crew/models/qwen3-embedding-0.6b.gguf"
fi
