#!/usr/bin/env bash
# Unattended run. The caps are starting values to tune.
cd "$(dirname "$0")" || exit 1
# Auto memory would let one run leave instructions for the next.
export CLAUDE_CODE_DISABLE_AUTO_MEMORY=1
# Unattended runs go straight to the API, not through a local proxy.
unset ANTHROPIC_BASE_URL

fail() { echo "FAIL: $*" >&2; return 1; }

draft_hash() { shasum -a 256 "$1" | cut -d' ' -f1; }

# The last review must be a PASS on exactly the draft that is there now.
gate() {
  local hash
  [ -f output/draft.md ] || { fail "no draft"; return 1; }
  [ -f logs/review.json ] || { fail "no review verdict"; return 1; }
  if ls logs/gate/*.start >/dev/null 2>&1; then
    fail "a review did not finish"; return 1
  fi
  hash=$(draft_hash output/draft.md)
  jq -e '.verdict == "PASS"' logs/review.json >/dev/null 2>&1 ||
    { fail "reviewer did not pass the draft"; return 1; }
  jq -e --arg h "$hash" '.start == $h and .stop == $h' logs/review.json >/dev/null 2>&1 ||
    { fail "draft changed during or after the review"; return 1; }
}

main() {
  [ -f SPEC.md ] || { fail "SPEC.md missing"; return 1; }
  if grep -qx 'TASK: (none)' SPEC.md; then
    echo "No task in SPEC.md; nothing to run."
    return 0
  fi

  local id log rc check previous stamp
  [ "$(LC_ALL=C grep -c '^ID:' SPEC.md)" = 1 ] ||
    { fail "SPEC.md needs exactly one ID: line"; return 1; }
  id=$(LC_ALL=C sed -n 's/^ID: //p' SPEC.md)
  printf '%s\n' "$id" | LC_ALL=C grep -qE '^[a-z0-9][a-z0-9-]{0,63}$' ||
    { fail "ID must match ^[a-z0-9][a-z0-9-]{0,63}\$"; return 1; }

  mkdir -p logs output || return 1
  # Nothing from an earlier run may count for this one.
  rm -rf logs/gate logs/review.json logs/previous-report.md || return 1
  stamp=$(date +%Y-%m-%d-%H%M%S)
  log="logs/run-$stamp.json"
  if [ -e output/draft.md ]; then
    mv output/draft.md "logs/run-$stamp.previous-draft.md" || return 1
  fi

  if grep -qx 'PREVIOUS: yes' SPEC.md; then
    # Newest passed report for this task only.
    previous=$(ls "reports/$id"/*.md 2>/dev/null | LC_ALL=C sort | tail -n 1)
    if [ -n "$previous" ]; then
      cp "$previous" logs/previous-report.md || return 1
    fi
  fi

  claude -p "/content-playbook" \
    --permission-mode dontAsk \
    --setting-sources project \
    --strict-mcp-config \
    --tools "Read,Grep,Glob,Edit,Write,Agent,Skill,WebSearch,WebFetch" \
    --allowedTools "Edit(/output/**),Agent,Skill,WebSearch,WebFetch" \
    --disallowedTools "Edit(~/.claude/**)" \
    --max-turns 30 --max-budget-usd 5 \
    --output-format json > "$log"
  rc=$?
  echo "Run log: $log"

  bash scripts/check.sh
  check=$?
  [ "$rc" -eq 0 ] || return "$rc"
  [ "$check" -eq 0 ] || return "$check"
  gate || return 1

  mkdir -p "reports/$id" && cp output/draft.md "reports/$id/$stamp.md" || return 1
  echo "PASS: saved reports/$id/$stamp.md"
}

main "$@"; exit
