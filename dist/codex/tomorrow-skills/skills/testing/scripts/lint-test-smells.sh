#!/usr/bin/env bash
# lint-test-smells.sh [files...]
# Reports test smells, one "file:line: rule: line" per finding: focused, skip-no-reason, hard-wait,
# non-retrying-assert, own-module-mock, tautology. Without files, reads every tracked test file
# (*.test.*, *.spec.*, *_test.*, test_*.py, __tests__/, tests/, e2e/). A line carrying
# "test-smell: allow" is skipped: put the reason next to it.
# Exit: 0 no finding; 1 findings; 64 usage error, or no file given outside a git repository.
set -uo pipefail

usage() { sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; esac

files=()
if [ $# -gt 0 ]; then
  for f in "$@"; do
    [ -f "$f" ] || { echo "no such file: $f" >&2; exit 64; }
    files+=("$f")
  done
else
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repository: pass the files" >&2; exit 64; }
  while IFS= read -r f; do [ -f "$f" ] && files+=("$f"); done < <(git ls-files |
    grep -E '(^|/)(__tests__|tests?|e2e)/|\.(test|spec)\.[A-Za-z]+$|_test\.[A-Za-z]+$|(^|/)test_[^/]*\.py$')
fi
[ "${#files[@]}" -gt 0 ] || { echo "ok: no test file"; exit 0; }

w='(^|[^A-Za-z0-9_.$])'
ref='#[0-9]+|https?://|reason[[:space:]]*=|[A-Z][A-Z0-9]+-[0-9]+'
rules=(
  "focused|${w}(it|test|describe|context|suite)\.only\(|${w}(fit|fdescribe)\("
  "skip-no-reason|${w}(it|test|describe|context|suite)\.skip\(|${w}(xit|xdescribe|xtest)\(|test\.fixme\(|#\[ignore\]|@pytest\.mark\.skip([[:space:]]*$|\(\))"
  "hard-wait|waitForTimeout\(|time\.sleep\(|thread::sleep\(|setTimeout\(.*\)[[:space:]]*\)|await[[:space:]]+(sleep|delay|wait)\([0-9]"
  "non-retrying-assert|expect\([[:space:]]*await[[:space:]][^;]*\.(isVisible|isHidden|isEnabled|isDisabled|isChecked|isEditable|textContent|innerText|innerHTML|getAttribute|inputValue|count)\("
  "own-module-mock|(vi|jest)\.(mock|doMock)\([[:space:]]*['\"\`](\.{1,2}/|@/|~/)"
  "tautology|expect\((true|false|1)\)\.(toBe|toEqual|toStrictEqual)\((true|false|1)\)|^[[:space:]]*assert[[:space:]]+True[[:space:]]*$|assert!\(true\)|assert_eq!\(true,[[:space:]]*true\)|assert[[:space:]]+1[[:space:]]*==[[:space:]]*1"
)

n=0
for rule in "${rules[@]}"; do
  name=${rule%%|*}
  re=${rule#*|}
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    case "$hit" in *"test-smell: allow"*) continue ;; esac
    if [ "$name" = skip-no-reason ] && grep -qE -- "$ref" <<<"${hit#*:*:}"; then continue; fi
    file=${hit%%:*}
    rest=${hit#*:}
    text=${rest#*:}
    printf '%s:%s: %s: %s\n' "$file" "${rest%%:*}" "$name" "${text#"${text%%[![:space:]]*}"}"
    n=$((n + 1))
  done < <(grep -nHE -- "$re" "${files[@]}" 2>/dev/null)
done

if [ "$n" -gt 0 ]; then
  echo "FAIL: $n test smell(s) in ${#files[@]} file(s)"
  exit 1
fi
echo "ok: no test smell in ${#files[@]} file(s)"
exit 0
