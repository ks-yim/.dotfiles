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

resolve_title_prefix() {
  local _hook_event="$1"
  local _reason="$2"
  local _fully_idle="$3"
  local _tool_name="$4"

  case "$_hook_event" in
    PreToolUse)
      case "$_tool_name" in
        ask_question)
          printf "%s" "❓ Input"
          return 0
          ;;
      esac
      return 1
      ;;
    Stop|"")
      if [[ "$_reason" == "USER_CANCELED" ]]; then
        return 1
      fi
      if [[ "$_fully_idle" == "false" ]]; then
        return 1
      fi
      printf "%s" "🔔 Done"
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

resolve_body() {
  local _hook_event="$1"
  local _tool_body="$2"
  local _transcript_path="$3"

  if [[ "$_hook_event" == "PreToolUse" ]]; then
    printf "%s" "$_tool_body"
    return 0
  fi

  if [[ -z "$_transcript_path" || ! -r "$_transcript_path" ]]; then
    return 0
  fi

  jq -rs '
    map(select(.type == "PLANNER_RESPONSE" and (.content // "") != ""))
    | last
    | .content // ""
    | gsub("[\\r\\n]+"; " ")
    | .[0:200]
  ' "$_transcript_path" 2>/dev/null || true
}

main() {
  local _payload=""
  local _hook_event=""
  local _reason=""
  local _fully_idle=""
  local _cwd=""
  local _transcript_path=""
  local _tool_name=""
  local _tool_body=""

  local _tmux_session=""
  local _tmux_session_attached=""
  local _tmux_window_name=""

  local _title_prefix=""
  local _project=""
  local _title=""
  local _body=""

  local _client=""

  _payload="$(cat)"
  if [[ -z "$_payload" ]]; then
    complete
  fi

  {
    IFS= read -r -d '' _hook_event
    IFS= read -r -d '' _reason
    IFS= read -r -d '' _fully_idle
    IFS= read -r -d '' _cwd
    IFS= read -r -d '' _transcript_path
    IFS= read -r -d '' _tool_name
    IFS= read -r -d '' _tool_body
  } < <(
    jq -j '
      (.hookEventName // ""), "\u0000",
      (.terminationReason // ""), "\u0000",
      (if .fullyIdle == false then "false" else "true" end), "\u0000",
      (.cwd // ""), "\u0000",
      (.transcriptPath // ""), "\u0000",
      (.toolCall.name // ""), "\u0000",
      (
        (
          (.toolCall.args.questions // null | if type == "array" then map(select(type == "object") | .question | select(type == "string" and length > 0)) | join(" / ") else "" end)
          | if length > 0 then . else null end
        )
        // (.toolCall.name | select(type == "string" and length > 0))
        // ""
        | gsub("[\\r\\n]+"; " ")
        | .[0:200]
      ), "\u0000"
    ' <<< "$_payload" 2>/dev/null || true
  ) || true

  _title_prefix="$(resolve_title_prefix "$_hook_event" "$_reason" "$_fully_idle" "$_tool_name")" \
    || complete

  if [[ -n "$_cwd" ]]; then
    _cwd="${_cwd%/}"
    _project="${_cwd##*/}"
  fi

  _title="$_title_prefix"
  if [[ -n "$_project" ]]; then
    _title="$_title @$_project"
  fi

  if [[ -n "${TMUX_PANE:-}" ]]; then
    IFS=$'\x1f' read -r _tmux_session _tmux_session_attached _tmux_window_name < <(
      tmux display-message -t "$TMUX_PANE" -p $'#S\x1f#{session_attached}\x1f#W' 2>/dev/null || true
    ) || true

    if [[ -n "$_tmux_window_name" ]]; then
      _title="$_title_prefix $_tmux_window_name${_project:+@$_project}"
    fi

    if [[ "$_tmux_session_attached" == "0" && -n "$_tmux_session" ]]; then
      _body="$(resolve_body "$_hook_event" "$_tool_body" "$_transcript_path")"
      _body="${_body:-$_title}"

      tmux set-option -t "$_tmux_session" @ai_agent_done "$_title" 2>/dev/null || true
      open -g "hammerspoon://notify-tmux?title=$(b64url "$_title")&body=$(b64url "$_body")&tmuxPane=$(b64url "${TMUX_PANE:-}")" >/dev/null 2>&1 || true
    fi
  fi

  while IFS= read -r _client; do
    if [[ -z "$_client" ]]; then
      continue
    fi
    tmux display-message -c "$_client" -d 5000 "$_title" 2>/dev/null || true
  done < <(tmux list-clients -F '#{client_tty}' 2>/dev/null || true)

  complete
}

main "$@" || exit 1
