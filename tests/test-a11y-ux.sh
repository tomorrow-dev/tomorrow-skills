#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

H=$(dirname "$SM")/../src/tomorrow-ui/skills/a11y-ux
A=$H/scripts/audit-a11y.sh
F=$H/evals/fixtures

sandbox
mkdir fake
# A fake npx: prints the report named by $AXE_REPORT or $PA11Y_REPORT; no report means a crash.
cat >fake/npx <<'SH'
#!/usr/bin/env bash
echo "$*" >>"$NPX_LOG"
case "$*" in
  *@axe-core/cli@*) r=${AXE_REPORT:-} ;;
  *pa11y@*) r=${PA11Y_REPORT:-} ;;
esac
[ -n "$r" ] && [ -f "$r" ] || { echo "Error: session not created: ChromeDriver mismatch" >&2; exit 1; }
cat "$r"
SH
chmod +x fake/npx
export PATH=$PWD/fake:$PATH NPX_LOG=$PWD/npx.log
echo '[{"violations": [], "incomplete": [{"id": "color-contrast"}]}]' >axe-clean.json
echo '[{"violations": [{"id": "label", "impact": "critical", "help": "Form elements must have labels", "helpUrl": "u", "nodes": [{}, {}]}, {"id": "region", "impact": "moderate", "help": "Content in landmarks", "helpUrl": "u", "nodes": [{}]}], "incomplete": []}]' >axe-bad.json
echo '[{"violations": [{"id": "heading-order", "impact": "moderate", "help": "Heading levels", "helpUrl": "u", "nodes": [{}]}], "incomplete": []}]' >axe-moderate.json
echo '[]' >pa11y-clean.json
echo '[{"type": "error", "code": "WCAG2AA.F68", "selector": "input", "message": "This form field should be labelled"}, {"type": "notice", "code": "n", "selector": "p", "message": "check"}]' >pa11y-bad.json

expect "audit: --help exits 0" 0 "$A" --help
contains "audit: --help names the pinned axe" "@axe-core/cli 4.14.1"
expect "audit: no page is a usage error" 64 "$A"
expect "audit: an unknown option is a usage error" 64 "$A" --nope x.html
expect "audit: a missing file is a usage error" 64 "$A" missing.html

export AXE_REPORT=$PWD/axe-clean.json PA11Y_REPORT=$PWD/pa11y-clean.json
expect "audit: a clean page passes" 0 "$A" "$F/div-button.html"
contains "audit: says what it did not test" "manual, untested by this script: keyboard walk"
contains "audit: passes on 0 Critical and 0 Serious" "PASS: 0 Critical, 0 Serious"
contains "audit: counts what axe leaves to a human" "1 to check by hand"
expect "audit: keeps both reports" 0 test -s a11y-reports/axe-div-button.html.json -a -s a11y-reports/pa11y-div-button.html.json
OUT=$(cat npx.log)
contains "audit: pins axe" "@axe-core/cli@4.14.1 file://"
contains "audit: a file becomes a file:// URL" "evals/fixtures/div-button.html"
contains "audit: axe runs the WCAG 2.2 AA tags" "--tags wcag2a,wcag2aa,wcag21a,wcag21aa,wcag22aa --stdout"
contains "audit: pins pa11y with both runners" "pa11y@10.0.0 file://"
contains "audit: pa11y uses WCAG2AA and JSON" "--runner axe --runner htmlcs --standard WCAG2AA --reporter json"

export AXE_REPORT=$PWD/axe-moderate.json
expect "audit: a Moderate violation alone does not fail" 0 "$A" --out r "$F/unlabeled-input.html"
contains "audit: but it is listed" "axe moderate: heading-order"

export AXE_REPORT=$PWD/axe-bad.json PA11Y_REPORT=$PWD/pa11y-bad.json
expect "audit: a Critical violation fails" 1 "$A" --out r "$F/unlabeled-input.html"
contains "audit: names the rule, its impact and its nodes" "axe critical: label x2"
contains "audit: counts Critical and Serious only" "axe: 1 Critical or Serious, 2 rule(s) violated"
contains "audit: lists the pa11y error" "pa11y error: WCAG2AA.F68 at input"
contains "audit: counts pa11y errors apart from notices" "pa11y: 1 error(s), 1 warning(s) or notice(s)"

export AXE_REPORT=$PWD/axe-clean.json PA11Y_REPORT=$PWD/pa11y-bad.json
expect "audit: a pa11y error alone fails" 1 "$A" --out r http://localhost:3000/signup
expect "audit: a URL gets a file-safe report name" 0 test -f r/pa11y-localhost_3000_signup.json

export AXE_REPORT='' PA11Y_REPORT=$PWD/pa11y-clean.json
expect "audit: a missing axe report fails, it is no pass" 2 "$A" --out r "$F/modal-no-focus-return.html"
contains "audit: says the report is missing" "axe: report missing or unreadable"
contains "audit: gives the ChromeDriver fix" "npx browser-driver-manager install chrome"
contains "audit: says the audit is incomplete" "FAIL: a report is missing"
echo 'not json' >garbage.json
export AXE_REPORT=$PWD/axe-bad.json PA11Y_REPORT=$PWD/garbage.json
expect "audit: an unreadable pa11y report wins over the findings" 2 "$A" --out r "$F/modal-no-focus-return.html"

export CHROMEDRIVER_PATH=/opt/chromedriver AXE_REPORT=$PWD/axe-clean.json PA11Y_REPORT=$PWD/pa11y-clean.json
: >npx.log
expect "audit: CHROMEDRIVER_PATH is passed to axe" 0 "$A" --out r "$F/div-button.html"
OUT=$(cat npx.log)
contains "audit: with its flag" "--chromedriver-path /opt/chromedriver"
unset CHROMEDRIVER_PATH

# Without npx, the audit is skipped, never passed.
mkdir bin
for t in bash jq sed mkdir rm cat dirname basename printf grep; do
  p=$(command -v "$t") && ln -s "$p" "bin/$t"
done
expect "audit: without npx it exits 3" 3 env PATH="$PWD/bin" "$A" "$F/div-button.html"
contains "audit: and says it is unassessed" "npx not found, skipped: accessibility unassessed"

done_testing
