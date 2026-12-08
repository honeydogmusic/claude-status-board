#!/usr/bin/env bash
# SessionStart 훅 (bash: 맥·리눅스, 윈도는 Git Bash).
# 프로젝트 폴더에서 위로 3단계까지 현황판을 찾아, 있으면 rules-board.md(+현황판 경로),
# 없으면 rules-none.md를 additionalContext JSON으로 출력한다. 항상 exit 0.
# 외부 명령·서브셸을 쓰지 않는다(윈도 Git Bash에서 fork가 느리고, 세션 시작 때 PATH가 비어 있을 수 있다).

BOARD_REL='_admin/현황/현황판.md'

main() {
  local here="${BASH_SOURCE[0]%/*}"
  [ "$here" = "${BASH_SOURCE[0]}" ] && here="."

  local dir="${CLAUDE_PROJECT_DIR:-$PWD}"
  dir="${dir//\\//}"
  # Git Bash의 /c/... 형식은 C:/... 로 바꾼다 (Claude가 읽을 경로)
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
    # 더 올라갈 수 없으면 멈춘다 (/ 또는 C: 같은 드라이브 루트)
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

  # JSON 문자열 이스케이프 (역슬래시를 맨 먼저)
  text="${text//\\/\\\\}"
  text="${text//\"/\\\"}"
  text="${text//$'\n'/\\n}"
  text="${text//$'\r'/\\r}"
  text="${text//$'\t'/\\t}"

  printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$text"
}

main 2>/dev/null
exit 0
