#!/usr/bin/env bash
# Cursor only. File tools may write inside output/ and nowhere else.
# Anything unclear is denied. Shell and MCP tools are not covered.
export LC_ALL=C

deny() {
  jq -n --arg m "Blocked by .cursor/hooks/guard.sh: $1" \
    '{permission: "deny", agent_message: $m, user_message: $m}'
  exit 0
}
allow() { echo '{"permission": "allow"}'; exit 0; }
lower() { printf '%s' "$1" | tr 'A-Z' 'a-z'; }

in=$(cat)
tool=$(printf '%s' "$in" | jq -r '.tool_name // empty') || exit 2
path=$(printf '%s' "$in" |
  jq -r '.tool_input | .file_path // .path // .target_directory // empty') || exit 2
root=$(cd -P "${CURSOR_PROJECT_DIR:-$PWD}" && pwd -P) || exit 2

# Sets $real to the path with ".", "//" and folder symlinks resolved.
resolve() {
  local p=$1 dir
  case "/$p/" in */../*) deny "'..' in path" ;; esac
  case "$p" in /*) ;; *) p=$root/$p ;; esac
  [ -L "$p" ] && deny "symlink"
  if [ -d "$p" ]; then
    real=$(cd -P "$p" && pwd -P) || deny "cannot resolve path"
  else
    dir=$(cd -P "$(dirname "$p")" 2>/dev/null && pwd -P) || deny "folder does not exist"
    real=$dir/$(basename "$p")
  fi
}

secret() {
  case "$(lower "$1")/" in */.env/*|*/secrets/*) return 0 ;; esac
  return 1
}

case "$tool" in
  Shell|Task|WebSearch|WebFetch|TodoWrite|MCP:*) allow ;;
  Read)
    [ -n "$path" ] || deny "no path"
    resolve "$path"
    secret "$real" && deny "secret file"
    allow ;;
  Grep|Glob)
    resolve "${path:-$root}"
    secret "$real" && deny "secret file"
    # A search from above would reach the secrets inside.
    if [ -e "$root/.env" ] || [ -e "$root/secrets" ]; then
      case "$(lower "$root")/" in "$(lower "$real")"/*) deny "search would reach .env or secrets/; search a subfolder" ;; esac
    fi
    allow ;;
  Write|Delete|StrReplace|EditNotebook)
    [ -n "$path" ] || deny "no path"
    [ -L "$root/output" ] && deny "output/ is a symlink"
    resolve "$path"
    case "$real" in "$root"/output/*) allow ;; esac
    deny "only output/ is writable. Ask a person to change other files." ;;
  *) deny "unknown tool: $tool" ;;
esac
