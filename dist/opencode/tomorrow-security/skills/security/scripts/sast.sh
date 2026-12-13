#!/usr/bin/env bash
# sast.sh [<base>]
# Static analysis with semgrep. With <base>, only findings new since that commit (--baseline-commit).
# Rules: $SEMGREP_CONFIG, else the project's .semgrep.yml, .semgrep.yaml or .semgrep/, else p/default.
# Exit: 0 no finding; 1 findings; 2 usage or not git; 3 semgrep missing or failed (unassessed, not clean).
set -uo pipefail

usage() { sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; esac
[ $# -le 1 ] || { usage >&2; exit 2; }

if ! command -v semgrep >/dev/null; then
  echo "semgrep not installed, skipped: static analysis unassessed (https://semgrep.dev/docs/getting-started/)"
  exit 3
fi
root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "not a git repository" >&2; exit 2; }
cd "$root" || exit 2

config=${SEMGREP_CONFIG:-}
if [ -z "$config" ]; then
  for c in .semgrep.yml .semgrep.yaml .semgrep; do
    [ -e "$c" ] && { config=$c; break; }
  done
fi
config=${config:-p/default}

args=(scan --config "$config" --error --metrics=off --quiet)
if [ $# -eq 1 ]; then
  git rev-parse --verify --quiet "$1^{commit}" >/dev/null || { echo "unknown base: $1" >&2; exit 2; }
  args+=(--baseline-commit "$(git rev-parse "$1")")
fi
semgrep "${args[@]}"
status=$?
case "$status" in
  0) echo "no finding (semgrep, $config${1:+, new since $1})"; exit 0 ;;
  1) exit 1 ;;
  *) echo "semgrep failed (exit $status): static analysis unassessed"; exit 3 ;;
esac
