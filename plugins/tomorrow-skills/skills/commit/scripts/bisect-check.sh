#!/usr/bin/env bash
# bisect-check.sh <base> [command...]
# Runs the command on every commit of <base>..HEAD (git rebase -x, in a throwaway worktree).
# <base> must be an ancestor of HEAD; merge commits in the range are linearised by the rebase.
# Default command: .tomorrow-skills/check; pass the command when the project declares its check elsewhere.
# Exit: 0 every commit passes; 1 one fails; 64 usage, not git, or <base> not an ancestor of HEAD.
set -uo pipefail

usage() { sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; "") usage >&2; exit 64 ;; esac
base=$1
shift
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repository" >&2; exit 64; }
git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "unknown base: $base" >&2; exit 64; }
git merge-base --is-ancestor "$base" HEAD || { echo "$base is not an ancestor of HEAD" >&2; exit 64; }
if [ $# -gt 0 ]; then
  cmd="$*"
elif [ -x "$(git rev-parse --show-toplevel)/.tomorrow-skills/check" ]; then
  cmd=.tomorrow-skills/check
else
  echo "no command given and no .tomorrow-skills/check" >&2
  exit 64
fi

n=$(git rev-list --count "$base..HEAD")
[ "$n" -gt 0 ] || { echo "no commit in $base..HEAD"; exit 0; }

tmp=$(mktemp -d)
cleanup() { git worktree remove --force "$tmp/wt" >/dev/null 2>&1; rm -rf "$tmp"; }
trap cleanup EXIT
git worktree add --quiet --detach "$tmp/wt" HEAD || exit 64

if (cd "$tmp/wt" && git -c core.hooksPath=/dev/null rebase --quiet -x "unset GIT_DIR GIT_WORK_TREE GIT_CONFIG_PARAMETERS; $cmd" "$base") >"$tmp/log" 2>&1; then
  echo "ok: $n commit(s) in $base..HEAD pass: $cmd"
  exit 0
fi
bad=$(git -C "$tmp/wt" log -1 --format='%h %s')
git -C "$tmp/wt" rebase --abort >/dev/null 2>&1
tail -n 20 "$tmp/log"
echo "FAIL: $cmd fails at $bad"
exit 1
