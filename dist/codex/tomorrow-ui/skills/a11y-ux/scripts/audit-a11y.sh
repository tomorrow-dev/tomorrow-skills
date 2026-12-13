#!/usr/bin/env bash
# audit-a11y.sh [--out <dir>] <url | file.html>...
# Audits each page with pinned axe (@axe-core/cli 4.14.1, WCAG 2.0-2.2 A and AA tags) and pinned pa11y
# (10.0.0, axe and HTML_CodeSniffer runners, WCAG2AA), keeps both JSON reports in <dir> (default
# a11y-reports/), and prints the violations by impact. Done means 0 Critical and 0 Serious.
# Exit: 0 no Critical or Serious; 1 Critical or Serious found; 2 a report is missing or unreadable;
# 3 npx or jq missing (skipped: unassessed, not clean); 64 usage.
# CHROMEDRIVER_PATH, when set, is passed to axe (a ChromeDriver matching the installed Chrome).
set -uo pipefail

AXE=@axe-core/cli@4.14.1
PA11Y=pa11y@10.0.0
TAGS=wcag2a,wcag2aa,wcag21a,wcag21aa,wcag22aa

usage() { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; }
out=a11y-reports
pages=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h | --help) usage; exit 0 ;;
    --out) [ $# -ge 2 ] || { usage >&2; exit 64; }; out=$2; shift 2 ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 64 ;;
    *) pages+=("$1"); shift ;;
  esac
done
[ ${#pages[@]} -gt 0 ] || { usage >&2; exit 64; }

for tool in npx jq; do
  if ! command -v "$tool" >/dev/null; then
    echo "$tool not found, skipped: accessibility unassessed (install Node.js 22.13+ and jq)"
    exit 3
  fi
done
mkdir -p "$out" || exit 64

status=0
for page in "${pages[@]}"; do
  case "$page" in
    http://* | https://* | file://*) url=$page ;;
    *)
      [ -f "$page" ] || { echo "no such page or file: $page" >&2; exit 64; }
      url="file://$(cd "$(dirname "$page")" && pwd)/$(basename "$page")"
      ;;
  esac
  case "$page" in *://*) name=$page ;; *) name=$(basename "$page") ;; esac
  slug=$(printf '%s' "$name" | sed -E 's#^[a-z]+://##; s#[^A-Za-z0-9._-]+#_#g; s#^_+|_+$##g')
  axe_json=$out/axe-$slug.json
  pa11y_json=$out/pa11y-$slug.json
  rm -f "$axe_json" "$pa11y_json"
  axe_opts=(--tags "$TAGS" --stdout)
  [ -z "${CHROMEDRIVER_PATH:-}" ] || axe_opts+=(--chromedriver-path "$CHROMEDRIVER_PATH")
  npx --yes "$AXE" "$url" "${axe_opts[@]}" >"$axe_json" 2>"$out/axe-$slug.log"
  npx --yes "$PA11Y" "$url" --runner axe --runner htmlcs --standard WCAG2AA --reporter json \
    --level none >"$pa11y_json" 2>"$out/pa11y-$slug.log"

  echo "== $page"
  if ! jq -e 'type == "array" and length > 0 and (.[0].violations | type == "array")' "$axe_json" >/dev/null 2>&1; then
    echo "  axe: report missing or unreadable ($axe_json, see $out/axe-$slug.log)"
    grep -qi chromedriver "$out/axe-$slug.log" 2>/dev/null &&
      echo "  axe: ChromeDriver does not match Chrome: npx browser-driver-manager install chrome, then set CHROMEDRIVER_PATH"
    status=2
  else
    jq -r '.[0].violations[] | "  axe \(.impact // "unknown"): \(.id) x\(.nodes | length): \(.help) (\(.helpUrl))"' "$axe_json"
    serious=$(jq '[.[0].violations[] | select(.impact == "critical" or .impact == "serious")] | length' "$axe_json")
    echo "  axe: $serious Critical or Serious, $(jq '.[0].violations | length' "$axe_json") rule(s) violated, $(jq '.[0].incomplete | length' "$axe_json") to check by hand"
    [ "$serious" -eq 0 ] || { [ "$status" -eq 2 ] || status=1; }
  fi
  if ! jq -e 'type == "array"' "$pa11y_json" >/dev/null 2>&1; then
    echo "  pa11y: report missing or unreadable ($pa11y_json, see $out/pa11y-$slug.log)"
    status=2
  else
    jq -r '.[] | select(.type == "error") | "  pa11y error: \(.code) at \(.selector): \(.message)"' "$pa11y_json"
    errors=$(jq '[.[] | select(.type == "error")] | length' "$pa11y_json")
    echo "  pa11y: $errors error(s), $(jq '[.[] | select(.type != "error")] | length' "$pa11y_json") warning(s) or notice(s)"
    [ "$errors" -eq 0 ] || { [ "$status" -eq 2 ] || status=1; }
  fi
done

echo "reports: $out/"
echo "manual, untested by this script: keyboard walk, focus return, screen reader, 200% zoom and 320px reflow, forced colors, the meaning of names and messages"
case $status in
  0) echo "PASS: 0 Critical, 0 Serious" ;;
  1) echo "FAIL: Critical or Serious violations" ;;
  2) echo "FAIL: a report is missing, the audit is incomplete" ;;
esac
exit "$status"
