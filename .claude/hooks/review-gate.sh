#!/usr/bin/env bash
# Records what the reviewer said and which draft it saw. run.sh judges it.
# Usage (from hooks): review-gate.sh start|handback|stop, hook JSON on stdin.
cd "$(dirname "$0")/../.." || exit 1
export LC_ALL=C
input=$(cat)
field() { printf '%s' "$input" | jq -r "$1 // empty"; }

[ "$(field .agent_type)" = "reviewer" ] || exit 0
id=$(field .agent_id | tr -cd 'A-Za-z0-9_-')
[ -n "$id" ] || exit 1
gate=logs/gate
mkdir -p "$gate" || exit 1

draft_hash() {
  [ -f output/draft.md ] || { echo none; return; }
  shasum -a 256 output/draft.md | cut -d' ' -f1
}

case "$1" in
  start)
    # An older verdict must not survive a newer review.
    rm -f logs/review.json "$gate/$id.report"
    draft_hash > "$gate/$id.start"
    ;;
  handback)
    field .tool_input.message > "$gate/$id.report"
    ;;
  stop)
    rm -f logs/review.json
    if [ -s "$gate/$id.report" ]; then
      message=$(cat "$gate/$id.report")
    else
      message=$(field .last_assistant_message)
    fi
    last=$(printf '%s\n' "$message" | grep -v '^[[:space:]]*$' | tail -n 1)
    verdict=FAIL
    [ "$last" = "VERDICT: PASS" ] && verdict=PASS
    start=$(cat "$gate/$id.start" 2>/dev/null)
    jq -n --arg verdict "$verdict" --arg start "$start" --arg stop "$(draft_hash)" \
      --arg message "$message" \
      '{verdict: $verdict, start: $start, stop: $stop, message: $message}' \
      > logs/review.json || exit 1
    rm -f "$gate/$id.start"
    ;;
esac
exit 0
