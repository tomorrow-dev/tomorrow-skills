#!/usr/bin/env bash
# find-polluter.sh --run '<command with {}>' (--check '<command>' | --creates <path>) <candidate...>
# Finds the first candidate test that leaves state behind: runs each candidate alone, in order (its own
# exit code is ignored), then the check. --check: the victim, e.g. the test that fails only with the
# others. --creates: a file or folder that must not appear. Without either, the run's own exit code is
# the check: pass '{} <victim>' to run each candidate before the victim in one process.
# The check must pass before any candidate runs. Each candidate runs once: N candidates, N runs.
# Exit: 0 polluter found and named; 1 no candidate pollutes; 2 the check fails before any candidate runs;
# 64 usage.
set -uo pipefail

usage() { sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; }
run='' check='' creates='' cands=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h | --help) usage; exit 0 ;;
    --run) run=${2:-}; shift ;;
    --check) check=${2:-}; shift ;;
    --creates) creates=${2:-}; shift ;;
    --) shift; cands+=("$@"); break ;;
    -*) echo "unknown option: $1" >&2; exit 64 ;;
    *) cands+=("$1") ;;
  esac
  shift
done
[ -n "$run" ] && [ ${#cands[@]} -gt 0 ] || { usage >&2; exit 64; }
[[ $run == *'{}'* ]] || { echo "--run needs {} where the candidate goes" >&2; exit 64; }
[ -n "$check" ] && [ -n "$creates" ] && { echo "--check or --creates, not both" >&2; exit 64; }

oracle() {
  if [ -n "$creates" ]; then [ ! -e "$creates" ]
  elif [ -n "$check" ]; then sh -c "$check" >/dev/null 2>&1
  else return 0; fi
}
if ! oracle; then
  if [ -n "$creates" ]; then echo "$creates already exists: remove it, then run again"
  else echo "the check fails before any candidate runs: that is a plain failure, not pollution"; fi
  exit 2
fi

i=0
for c in "${cands[@]}"; do
  i=$((i + 1))
  q=$(printf '%q' "$c")
  if sh -c "${run//\{\}/$q}" >/dev/null 2>&1; then ok=1; else ok=0; fi
  if [ -z "$check$creates" ]; then
    [ "$ok" -eq 1 ] && continue
  elif oracle; then
    continue
  fi
  echo "polluter: $c (candidate $i of ${#cands[@]})"
  [ -n "$creates" ] && ls -ld "$creates"
  exit 0
done
echo "no polluter among ${#cands[@]} candidates"
exit 1
