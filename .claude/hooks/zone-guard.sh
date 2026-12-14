#!/usr/bin/env bash
# PreToolUse guard: uncommitted work may touch openspec/ (specs) or the rest of
# the repo (code), never both. tasks.md, README.md and CLAUDE.md are exempt.
# Requires jq. Covers Edit/Write/NotebookEdit only, not shell commands.
set -euo pipefail

root="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
file="$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')"

zone() { # repo-relative path -> specs | code | none
  case "$1" in
    tasks.md | */tasks.md | README.md | CLAUDE.md) echo none ;;
    openspec/*) echo specs ;;
    *) echo code ;;
  esac
}

case "$file" in
  "") exit 0 ;;
  "$root"/*) file="${file#"$root"/}" ;;
  /*) exit 0 ;;
esac

target="$(zone "$file")"
[ "$target" = none ] && exit 0
other=code
[ "$target" = code ] && other=specs

while IFS= read -r -d '' entry; do
  path="${entry:3}"
  # With -z, a rename or copy is followed by its original path.
  case "${entry:0:2}" in *R* | *C*) IFS= read -r -d '' _ ;; esac
  if [ "$(zone "$path")" = "$other" ]; then
    jq -cn --arg r "Zone guard: cannot edit $file ($target zone) while $path ($other zone) has uncommitted changes. Commit or stash it first." \
      '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
    exit 0
  fi
done < <(git -C "$root" status --porcelain -z --untracked-files=all)
