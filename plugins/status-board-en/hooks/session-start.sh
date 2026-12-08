#!/usr/bin/env bash
# SessionStart hook (bash: macOS, Linux; Git Bash on Windows).
# Looks for the status board up to 3 levels above the project folder and prints rules-board.md (+ board path)
# or rules-none.md as additionalContext JSON. Always exits 0.
# No external commands or subshells: forks are slow in Git Bash and PATH may be empty at session start.

BOARD_REL='_admin/status/board.md'

main() {
  local here="${BASH_SOURCE[0]%/*}"
  [ "$here" = "${BASH_SOURCE[0]}" ] && here="."

  local dir="${CLAUDE_PROJECT_DIR:-$PWD}"
  dir="${dir//\\//}"
  # Turn Git Bash /c/... paths into C:/... (the form Claude reads)
  case "${OSTYPE:-}" in
    msys*|cygwin*)
      if [[ $dir =~ ^/([A-Za-z])(/.*)?$ ]]; then
        dir="${BASH_REMATCH[1]^^}:${BASH_REMATCH[2]:-/}"
      fi
      ;;
  esac
  dir="${dir%/}"
  [ -z "$dir" ] && dir="/"

  local found="" d="$dir" i parent
  for i in 0 1 2 3; do
    if [ -f "$d/$BOARD_REL" ]; then
      found="$d/$BOARD_REL"
      break
    fi
    parent="${d%/*}"
    # Stop at the top (/ or a drive root such as C:)
    if [ -z "$parent" ] || [ "$parent" = "$d" ]; then
      break
    fi
    d="$parent"
  done

  local rules_file text="" line
  if [ -n "$found" ]; then
    rules_file="$here/rules-board.md"
  else
    rules_file="$here/rules-none.md"
  fi
  [ -f "$rules_file" ] || return 0
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    text+="$line"$'\n'
  done < "$rules_file"
  [ -n "$found" ] && text="${text//"{{BOARD}}"/$found}"

  # JSON string escaping (backslash first)
  text="${text//\\/\\\\}"
  text="${text//\"/\\\"}"
  text="${text//$'\n'/\\n}"
  text="${text//$'\r'/\\r}"
  text="${text//$'\t'/\\t}"

  printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$text"
}

main 2>/dev/null
exit 0
