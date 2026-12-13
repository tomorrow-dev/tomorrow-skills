#!/usr/bin/env bash
# secrets-scan.sh <base> | --history | --dir <path>
# Secrets with gitleaks: <base> scans the commits <base>..HEAD, staged and unstaged changes and untracked
# files; --history every commit; --dir a folder or a build output (.next/static, dist). Output redacted.
# Exit: 0 clean; 1 secrets found; 2 usage or not git; 3 gitleaks missing (unassessed, not clean).
set -uo pipefail

usage() { sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; "") usage >&2; exit 2 ;; esac

if ! command -v gitleaks >/dev/null; then
  echo "gitleaks not installed, skipped: secrets unassessed (https://github.com/gitleaks/gitleaks)"
  exit 3
fi
gl() { gitleaks "$@" --no-banner --no-color --redact --verbose --log-level warn --exit-code 1; }

if [ "$1" = --dir ]; then
  [ $# -eq 2 ] && [ -e "$2" ] || { echo "usage: secrets-scan.sh --dir <existing path>" >&2; exit 2; }
  gl dir "$2" && { echo "no secret found in $2"; exit 0; }
  exit 1
fi

root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "not a git repository" >&2; exit 2; }
cd "$root" || exit 2
if [ "$1" = --history ]; then
  [ $# -eq 1 ] || { usage >&2; exit 2; }
  gl git . && { echo "no secret found in the history"; exit 0; }
  exit 1
fi

[ $# -eq 1 ] || { usage >&2; exit 2; }
base=$1
git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "unknown base: $base" >&2; exit 2; }
found=0
if [ "$(git rev-list --count "$base..HEAD")" -gt 0 ]; then
  gl git --log-opts="$base..HEAD" . || found=1
fi
gl git --pre-commit --staged . || found=1
gl git --pre-commit . || found=1
while IFS= read -r -d '' f; do
  gl dir "$f" || found=1
done < <(git ls-files -z --others --exclude-standard)
[ "$found" -eq 0 ] && echo "no secret found since $base (commits, staged, unstaged, untracked)"
exit "$found"
