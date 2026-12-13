#!/usr/bin/env bash
# diff-after-agent.sh <base> [allowed path prefix...]
# What changed since <base> (commits, worktree, untracked), after a subagent reported success.
# Changes already in the worktree before the delegation count too: start clean, or baseline them first.
# Exit: 0 changes in scope; 1 nothing changed; 2 changes outside the allowed paths; 64 usage or not git.
set -uo pipefail

usage() { sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; "") usage >&2; exit 64 ;; esac
base=$1
shift
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repository" >&2; exit 64; }
git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "unknown base: $base" >&2; exit 64; }

files=$( { git diff --name-only "$base"; git ls-files --others --exclude-standard; } | sort -u)
if [ -z "$files" ]; then
  echo "no change since $base: the report is not backed by a diff"
  exit 1
fi
git status --short
git diff --stat "$base"

[ $# -eq 0 ] && exit 0
out=()
while IFS= read -r f; do
  ok=0
  for p in "$@"; do
    case "$f" in "${p%/}" | "${p%/}"/*) ok=1 ;; esac
  done
  [ "$ok" -eq 1 ] || out+=("$f")
done <<<"$files"
if [ ${#out[@]} -gt 0 ]; then
  echo "outside the allowed paths:"
  printf '  %s\n' "${out[@]}"
  exit 2
fi
exit 0
