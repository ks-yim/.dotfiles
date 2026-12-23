#!/usr/bin/env bash
set -euo pipefail

complete() {
  echo '{}'
  exit 0
}

b64url() {
  local _input="${1:-}"
  if [[ -z "$_input" ]]; then
    return 0
  fi
  printf "%s" "$_input" | base64 | tr -d '\n' | tr '+/' '-_' | tr -d '='
}

main() {
  local _payload=""
  local _reason=""
  local _fully_idle=""
  local _cwd=""
  local _transcript_path=""

  local _tmux_session=""
  local _tmux_session_attached=""
  local _tmux_window_name=""

  local _project=""
  local _title=""
  local _body=""
  
  local _client=""

  _payload="$(cat)"
  if [[ -z "$_payload" ]]; then
    complete
  fi

  {
    IFS= read -r -d '' _reason 
    IFS= read -r -d '' _fully_idle 
    IFS= read -r -d '' _cwd 
    IFS= read -r -d '' _transcript_path
  } < <(
    jq -j '
      (.terminationReason // ""), "\u0000",
      (if .fullyIdle == false then "false" else "true" end), "\u0000",
      (.cwd // ""), "\u0000",
      (.transcriptPath // ""), "\u0000"
    ' <<< "$_payload" 2>/dev/null || true
  ) || true

  if [[ -n "$_reason" && "$_reason" == "USER_CANCELED" ]]; then
    complete
  fi
  if [[ "$_fully_idle" == "false" ]]; then
    complete
  fi

  if [[ -n "$_cwd" ]]; then
    _cwd="${_cwd%/}"
    _project="${_cwd##*/}"
  fi

  _title="🔔 Done"
  if [[ -n "$_project" ]]; then
    _title="$_title @$_project"
  fi

  if [[ -n "${TMUX_PANE:-}" ]]; then
    IFS=$'\x1f' read -r _tmux_session _tmux_session_attached _tmux_window_name < <(
        tmux display-message -t "$TMUX_PANE" -p $'#S\x1f#{session_attached}\x1f#W' 2>/dev/null || true
    ) || true

    if [[ -n "$_tmux_window_name" ]]; then
      _title="🔔 Done $_tmux_window_name${_project:+@$_project}"
    fi

    if [[ -n "$_transcript_path" && -r "$_transcript_path" ]]; then
      _body="$(jq -rs '
        map(select(.type == "PLANNER_RESPONSE" and (.content // "") != ""))
        | last
        | .content // ""
        | gsub("[\\r\\n]+"; " ")
        | .[0:200]
      ' "$_transcript_path" 2>/dev/null || true)"
    fi
    _body="${_body:-$_title}"

    if [[ "$_tmux_session_attached" == "0" && -n "$_tmux_session" ]]; then
      tmux set-option -t "$_tmux_session" @ai_agent_done "$_title" 2>/dev/null || true
      open -g "hammerspoon://notify-tmux?title=$(b64url "$_title")&body=$(b64url "$_body")&tmuxPane=$(b64url "${TMUX_PANE:-}")" >/dev/null 2>&1 || true
    fi
  fi

  while IFS= read -r _client; do
    if [[ -z "$_client" ]]; then
      continue
    fi
    tmux display-message -c "$client" -d 5000 "$_title" 2>/dev/null || true
  done < <(tmux list-clients -F '#{client_tty}' 2>/dev/null || true)

  complete
}

main "$@" || exit 1
