# Tool shorthands.
# Vendored from omarchy-zsh, minus the ones tied to tools not installed here
# (`c`/opencode, `cy`/codex, `r`/rails).

# Clear scrollback, then Claude with permission prompts off.
# Drops ANTHROPIC_API_KEY so Claude uses the claude.ai subscription; the key
# (from api-keys) is for opencode.
cx() {
  printf "\033[2J\033[3J\033[H"
  env -u ANTHROPIC_API_KEY claude --permission-mode bypassPermissions "$@"
}

# Opt in to the API key: drop it from Claude's rejected list so Claude asks
# about it again, then start Claude with the key visible. e.g. `cx-api --continue`
cx-api() {
  if [ -z "${ANTHROPIC_API_KEY:-}" ]; then
    echo "cx-api: ANTHROPIC_API_KEY is not set" >&2
    return 1
  fi
  local cfg="$HOME/.claude.json" tmp
  if [ -f "$cfg" ]; then
    tmp=$(mktemp "$cfg.XXXXXX") || return 1
    if jq --arg key "$ANTHROPIC_API_KEY" '
        if .customApiKeyResponses.rejected then
          .customApiKeyResponses.rejected |= map(select(. != ($key[-20:])))
        else . end' "$cfg" >"$tmp"; then
      chmod 600 "$tmp" && mv "$tmp" "$cfg"
    else
      rm -f "$tmp"
      return 1
    fi
  fi
  claude --permission-mode bypassPermissions "$@"
}

alias d='docker'
alias t='tmux attach || tmux new -s Work'

# tmux dev layout with Claude in the agent pane.
# `tdl` is defined in functions/tmux.zsh and requires an active tmux session.
alias ix='tdl cx'

# nvim, defaulting to the current directory.
n() {
  if [ "$#" -eq 0 ]; then
    command nvim .
  else
    command nvim "$@"
  fi
}
