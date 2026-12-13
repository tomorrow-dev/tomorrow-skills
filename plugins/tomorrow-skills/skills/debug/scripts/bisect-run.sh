#!/usr/bin/env bash
# bisect-run.sh [--here] <good> [<bad>] -- <command...>
# Finds the first commit of <good>..<bad> (default HEAD) where the command fails, with git bisect run.
# The command is the oracle: 0 good, 125 skip (cannot test this commit), 1-127 bad. It must pass on <good>
# and fail on <bad>; that is checked first. Runs in a throwaway worktree (untracked files such as
# node_modules are absent there: the command installs or builds what it needs); --here bisects the
# current worktree, which must have no tracked change, and resets it afterwards.
# Exit: 0 first bad commit found; 1 no single commit (only skipped ones left); 2 the command does not
# separate <good> from <bad>; 64 usage, not git, unknown commit, or <good> not an ancestor of <bad>.
set -uo pipefail

usage() { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; }
here=0 refs=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h | --help) usage; exit 0 ;;
    --here) here=1 ;;
    --) shift; break ;;
    *) refs+=("$1") ;;
  esac
  shift
done
if [ ${#refs[@]} -lt 1 ] || [ ${#refs[@]} -gt 2 ] || [ $# -eq 0 ]; then usage >&2; exit 64; fi
good=${refs[0]} bad=${refs[1]:-HEAD} cmd="$*"
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repository" >&2; exit 64; }
for r in "$good" "$bad"; do
  git rev-parse --verify --quiet "$r^{commit}" >/dev/null || { echo "unknown commit: $r" >&2; exit 64; }
done
good=$(git rev-parse "$good^{commit}") bad=$(git rev-parse "$bad^{commit}")
git merge-base --is-ancestor "$good" "$bad" || { echo "$good is not an ancestor of $bad" >&2; exit 64; }
[ "$good" != "$bad" ] || { echo "good and bad are the same commit" >&2; exit 64; }
[ -e "$(git rev-parse --git-path BISECT_LOG)" ] && { echo "a bisect is already in progress: git bisect reset" >&2; exit 64; }

oracle="unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_CONFIG_PARAMETERS; $cmd"
tmp=$(mktemp -d) orig=''
cleanup() {
  git -C "$wt" bisect reset >/dev/null 2>&1
  if [ "$here" -eq 1 ]; then
    git -C "$wt" checkout --quiet "$orig"
  else
    git worktree remove --force "$wt" >/dev/null 2>&1
  fi
  rm -rf "$tmp"
}
if [ "$here" -eq 1 ]; then
  if ! git diff --quiet || ! git diff --cached --quiet; then
    echo "--here needs a worktree without tracked changes" >&2; rm -rf "$tmp"; exit 64
  fi
  wt=$(git rev-parse --show-toplevel)
  orig=$(git symbolic-ref -q --short HEAD || git rev-parse HEAD)
else
  wt=$tmp/wt
  git worktree add --quiet --detach "$wt" "$bad" || { rm -rf "$tmp"; exit 64; }
fi
trap cleanup EXIT

probe() { # probe <commit>: the oracle's exit code on that commit
  git -C "$wt" checkout --quiet --detach "$1" || return 64
  (cd "$wt" && sh -c "$oracle") >"$tmp/probe" 2>&1
}
probe "$good"; g=$?
probe "$bad"; b=$?
if [ "$g" -ne 0 ] || [ "$b" -eq 0 ] || [ "$b" -eq 125 ] || [ "$b" -gt 127 ]; then
  echo "the command does not separate good from bad: exit $g on $(git log -1 --format=%h "$good"), $b on $(git log -1 --format=%h "$bad") (want 0, then 1-127 except 125)"
  tail -n 20 "$tmp/probe"
  exit 2
fi

git -C "$wt" bisect start "$bad" "$good" >/dev/null || exit 64
(cd "$wt" && git bisect run sh -c "$oracle") >"$tmp/log" 2>&1
first=$(sed -n 's/^\([0-9a-f]\{7,\}\) is the first bad commit$/\1/p' "$tmp/log" | head -n 1)
if [ -n "$first" ]; then
  echo "first bad commit: $(git log -1 --format='%h %s' "$first")"
  git show --stat --format='%H%nAuthor: %an <%ae>%nDate:   %ad%n%n    %s%n' "$first" | head -n 30
  exit 0
fi
tail -n 20 "$tmp/log"
if grep -q "only 'skip'ped commits left" "$tmp/log"; then
  echo "no single first bad commit: the candidates above were all skipped (exit 125)"
  exit 1
fi
echo "git bisect run stopped without an answer (an exit above 127 aborts it)"
exit 1
