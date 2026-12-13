#!/usr/bin/env bash
# The security hub's scripts, with fake gitleaks and semgrep.
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

H=$(dirname "$SM")/../src/tomorrow-security/skills/security/scripts
LOG=$(mktemp)
DIRS+=("$LOG")
export LOG

sandbox
git config user.email t@t && git config user.name t
echo a >a.txt && git add -A && git commit -q -m "chore: base"
base=$(git rev-parse HEAD)
mkdir fake
export PATH=$PWD/fake:/usr/bin:/bin

# A missing tool is skipped, and says the area is unassessed
expect "help exits 0" 0 "$H/secrets-scan.sh" --help
expect "no argument is a usage error" 2 "$H/secrets-scan.sh"
expect "no gitleaks: skipped" 3 "$H/secrets-scan.sh" "$base"
contains "and unassessed" "secrets unassessed"
expect "no semgrep: skipped" 3 "$H/sast.sh" "$base"
contains "and unassessed" "static analysis unassessed"

# gitleaks: exits 1 when one of its arguments matches $LEAK_ON
cat >fake/gitleaks <<'SH'
#!/bin/sh
echo "gitleaks $*" >>"$LOG"
case " $* " in *" ${LEAK_ON:-none} "*) echo "Finding: REDACTED"; exit 1 ;; esac
exit 0
SH
chmod +x fake/gitleaks
expect "an unknown base is a usage error" 2 "$H/secrets-scan.sh" nope
expect "nothing new: clean" 0 "$H/secrets-scan.sh" "$base"
contains "and says what it scanned" "commits, staged, unstaged, untracked"
expect "output is redacted" 0 grep -q -- "--redact" "$LOG"
echo b >b.txt && git add b.txt && git commit -q -m "feat: b"
: >"$LOG"
expect "a commit range is scanned" 0 "$H/secrets-scan.sh" "$base"
expect "with the range of the base" 0 grep -q -- "--log-opts=$base..HEAD" "$LOG"
echo c >new.txt
expect "a leak in an untracked file fails" 1 env LEAK_ON=new.txt "$H/secrets-scan.sh" "$base"
expect "a leak in staged changes fails" 1 env LEAK_ON=--staged "$H/secrets-scan.sh" "$base"
expect "history mode" 0 "$H/secrets-scan.sh" --history
expect "a leak in history fails" 1 env LEAK_ON=git "$H/secrets-scan.sh" --history
expect "dir mode needs an existing path" 2 "$H/secrets-scan.sh" --dir nowhere
expect "a leak in a build folder fails" 1 env LEAK_ON=dir "$H/secrets-scan.sh" --dir fake

# semgrep: exits $SEMGREP_EXIT
cat >fake/semgrep <<'SH'
#!/bin/sh
echo "semgrep $*" >>"$LOG"
exit "${SEMGREP_EXIT:-0}"
SH
chmod +x fake/semgrep
: >"$LOG"
expect "no finding passes" 0 "$H/sast.sh"
expect "default rules" 0 grep -q -- "--config p/default" "$LOG"
expect "findings fail" 1 env SEMGREP_EXIT=1 "$H/sast.sh" "$base"
expect "only new findings with a base" 0 grep -q -- "--baseline-commit $base" "$LOG"
expect "a semgrep crash is unassessed" 3 env SEMGREP_EXIT=2 "$H/sast.sh"
contains "and says so" "unassessed"
expect "an unknown base is a usage error" 2 "$H/sast.sh" nope
printf 'rules: []\n' >.semgrep.yml
: >"$LOG"
expect "the project's rules win" 0 "$H/sast.sh"
expect "and are passed" 0 grep -q -- "--config .semgrep.yml" "$LOG"
cd / && expect "outside git is a usage error" 2 "$H/secrets-scan.sh" HEAD
expect "for sast too" 2 "$H/sast.sh"

done_testing
