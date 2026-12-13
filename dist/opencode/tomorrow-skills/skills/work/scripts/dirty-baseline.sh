#!/usr/bin/env bash
# dirty-baseline.sh save|check [file]
# Record the worktree's modified and untracked files with their content hash (save), then prove later
# that none of them was altered or removed (check). The record defaults to .git/work-dirty-baseline.
# Exit: 0 clean, or saved; 2 a recorded file changed or vanished; 64 usage, not git, or no record.
set -uo pipefail

usage() { sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; save | check) ;; *) usage >&2; exit 64 ;; esac
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repository" >&2; exit 64; }
top=$(git rev-parse --show-toplevel)
record=${2:-$(git rev-parse --absolute-git-dir)/work-dirty-baseline}
case "$record" in /*) ;; *) record=$PWD/$record ;; esac
cd "$top" || exit 64

hash_of() { if [ -e "$1" ]; then git hash-object -- "$1"; else echo deleted; fi; }

if [ "$1" = save ]; then
  : >"$record"
  while IFS= read -r -d '' entry; do
    f=${entry:3}
    [ "$top/$f" = "$record" ] && continue
    printf '%s\t%s\n' "$(hash_of "$f")" "$f" >>"$record"
  done < <(git status --porcelain -z --untracked-files=all --no-renames)
  echo "saved $(wc -l <"$record" | tr -d ' ') dirty files to $record"
  exit 0
fi

[ -f "$record" ] || { echo "no baseline at $record: run save first" >&2; exit 64; }
changed=0
while IFS=$'\t' read -r h f; do
  [ -n "$f" ] || continue
  now=$(hash_of "$f")
  if [ "$now" != "$h" ]; then
    [ "$now" = deleted ] && echo "removed: $f" || echo "altered: $f"
    changed=1
  fi
done <"$record"
[ "$changed" -eq 0 ] && { echo "every file dirty at the start is untouched"; exit 0; }
exit 2
