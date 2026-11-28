#!/usr/bin/env bash
# Keep the last completed main request per session for user-visible messages.
set -u
command -v jq >/dev/null || exit 0
input=$(cat)
sid=$(jq -er '.session_id' <<<"$input") || exit 0
[[ "$sid" =~ ^[a-zA-Z0-9_-]{1,128}$ ]] || exit 0
jq -e '(.agent_type // .agent_id // "") == ""' <<<"$input" >/dev/null || exit 0
dir="${XDG_STATE_HOME:-$HOME/.local/state}/codex-team/usage"
umask 077
mkdir -p "$dir" || exit 0
file="$dir/$sid"
case "$1" in
  record)
    [[ $(jq -r '.status' <<<"$input") == completed ]] || exit 0
    tokens=$(jq -er '.token_usage |
      (.total_tokens // (if .input_tokens != null and .output_tokens != null then
      .input_tokens + .output_tokens else null end)) | numbers' <<<"$input") || { rm -f -- "$file"; exit 0; }
    temp=$(mktemp "$dir/.usage.XXXXXX") || exit 0
    printf '%s\n' "$tokens" >"$temp" && mv "$temp" "$file"
    ;;
  clear) rm -f -- "$file" ;;
  alert|stamp)
    tokens=""
    if [[ -f "$file" ]]; then read -r tokens <"$file"; fi
    if [[ "$1" == stamp ]]; then
      message=$(date '+%a %Y-%m-%d %H:%M:%S %Z')
      if [[ "$tokens" =~ ^[0-9]+$ ]]; then message+=" · context $tokens tokens"; fi
    else
      threshold=${CONTEXT_ALERT_TOKENS:-256000}
      [[ "$tokens" =~ ^[0-9]+$ && "$threshold" =~ ^[0-9]+$ ]] || exit 0
      (( tokens >= threshold )) || exit 0
      message="Context is at $tokens tokens, past the $threshold alert threshold."
    fi
    jq -cn --arg m "$message" '{systemMessage:$m}'
    ;;
esac
exit 0
