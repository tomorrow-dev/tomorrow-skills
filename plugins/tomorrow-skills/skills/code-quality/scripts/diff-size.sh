#!/usr/bin/env bash
# diff-size.sh [<base>] [--max <lines>] [--exclude <glob>]...
# Counts the lines a change adds and deletes since its merge-base with <base> (default: origin/HEAD, main or
# master), working tree and untracked files included, lock files, snapshots, minified and binary files left out.
# Prints the total and the largest files; fails when the total is over --max (default 400).
# Exit: 0 within the limit; 1 over it; 64 usage, not git, or no base found.
set -uo pipefail

usage() { sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; }
base="" max=400
excludes=('*.lock' '*-lock.json' '*-lock.yaml' 'go.sum' '*.snap' '*.min.js' '*.min.css' '*.map')
while [ $# -gt 0 ]; do
  case $1 in
    -h | --help) usage; exit 0 ;;
    --max) [[ ${2:-} =~ ^[0-9]+$ ]] || { usage >&2; exit 64; }; max=$2; shift 2 ;;
    --exclude) [ -n "${2:-}" ] || { usage >&2; exit 64; }; excludes+=("$2"); shift 2 ;;
    -*) usage >&2; exit 64 ;;
    *) [ -z "$base" ] || { usage >&2; exit 64; }; base=$1; shift ;;
  esac
done

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repository" >&2; exit 64; }
if [ -z "$base" ]; then
  for b in origin/HEAD main master; do
    git rev-parse --verify --quiet "$b^{commit}" >/dev/null && { base=$b; break; }
  done
  [ -n "$base" ] || { echo "no base given and no origin/HEAD, main or master" >&2; exit 64; }
fi
git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "unknown base: $base" >&2; exit 64; }
mb=$(git merge-base "$base" HEAD) || { echo "$base shares no history with HEAD" >&2; exit 64; }
cd "$(git rev-parse --show-toplevel)" || exit 64

excluded() {
  local g
  for g in "${excludes[@]}"; do
    # shellcheck disable=SC2053 # the glob is meant to match
    [[ $1 == $g || ${1##*/} == $g ]] && return 0
  done
  return 1
}

rows=$({
  git diff --numstat "$mb" --
  git ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
    if grep -Iq . "$f" 2>/dev/null; then printf '%s\t0\t%s\n' "$(wc -l <"$f" | tr -d ' ')" "$f"; else printf -- '-\t-\t%s\n' "$f"; fi
  done
})

total=0 files=0 skipped=0 list=""
while IFS=$'\t' read -r add del file; do
  [ -n "$file" ] || continue
  if [ "$add" = - ] || excluded "$file"; then skipped=$((skipped + 1)); continue; fi
  n=$((add + del))
  total=$((total + n)) files=$((files + 1))
  list+="$n"$'\t'"$file"$'\n'
done <<<"$rows"

echo "$total lines changed in $files files since $(git rev-parse --short "$mb") ($base), limit $max; $skipped generated or binary files left out"
[ -z "$list" ] || printf '%s' "$list" | sort -rn | head -5 | sed 's/^/  /'
if [ "$total" -gt "$max" ]; then
  echo "FAIL: over $max lines: split the change (structure first, then behaviour, one concern per review)"
  exit 1
fi
exit 0
