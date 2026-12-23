#!/usr/bin/env bash
set -euo pipefail

complete() {
  echo '{}'
  exit 0
}

b64url() {
  if [[ -n "$1" ]]; then
    printf "%s" "$1" | base64 -b 0 | tr '+/' '-_' | tr -d '='
  else
    echo ""
  fi
}

main() {
  local _payload
  local _project
  local _cwd
  local _label
  local _tmux_session 
  local _tmux_session_attached
  local _tmux_pane_info

  _payload="$(cat)"

  if [[ "$_payload" =~ \"terminationReason\"[[:space:]]*:[[:space:]]*\"USER_CANCELED\" ]]; then
    complete
  fi

  if [[ "$_payload" =~ \"fullyIdle\"[[:space:]]*:[[:space:]]*false ]]; then
    complete
  fi 

  _project="agy"
  if [[ "$_payload" =~ \"cwd\"[[:space:]]*:[[:space:]]*\"([^\"]+)\" ]]; then
    _cwd="${BASH_REMATCH[1]}"
    _cwd="${_cwd%/}"
    _project="${_cwd##*/}"
  fi

  _label="$_project"

  if [[ -n "${TMUX_PANE:-}" ]]; then
    _tmux_session="$(tmux display-message -t "$TMUX_PANE" -p '#S' 2>/dev/null || true)"
    _tmux_session_attached="$(tmux display-message -t "$TMUX_PANE" -p '#{session_attached}' 2>/dev/null || true)"
    _tmux_pane_info="$(tmux display-message -t "$TMUX_PANE" -p '#S:#I.#P (#W)' 2>/dev/null || true)"

    if [[ -n "$_tmux_pane_info" ]]; then
      _label="$_tmux_pane_info - $_project"
    fi

    if [[ "$_tmux_session_attached" == "0" && -n "$_tmux_session" ]]; then
      tmux set-option -t "$_tmux_session" @ai_agent_done "🔔 AI Agent DONE" 2>/dev/null || true
      open -g "hammerspoon://notify-tmux?title=$(b64url "agy done")&body=$(b64url "$_label")&tmuxPane=$(b64url "${TMUX_PANE:-}")" >/dev/null 2>&1 || true
    fi
  fi

  while IFS= read -r client; do
    if [[ -z "$client" ]]; then
      continue
    fi
    tmux display-message -c "$client" -d 5000 "Agent done: $_label" 2>/dev/null || true
  done < <(tmux list-clients -F '#{client_tty}' 2>/dev/null || true)

  complete
}

main "$@" || exit 1
