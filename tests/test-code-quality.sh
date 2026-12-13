#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

D=$(dirname "$SM")/../src/tomorrow-skills/skills/code-quality/scripts/diff-size.sh

sandbox
git config user.email t@t && git config user.name t
expect "--help exits 0" 0 "$D" --help
expect "a bad --max is a usage error" 64 "$D" --max lots
expect "an unknown option is a usage error" 64 "$D" --nope
echo a >a && git add -A && git commit -q -m "chore: base" && git branch -M main
expect "an unknown base is a usage error" 64 "$D" nope
expect "an empty change passes" 0 "$D"
contains "and finds main as the base" "(main)"
git checkout -q -b work
seq 1 30 >code.ts && git add -A && git commit -q -m "feat: code"
seq 1 5 >>a
seq 1 10 >new.ts
seq 1 500 >package-lock.json
printf '\0\1\2' >img.bin
expect "committed, modified and untracked lines are counted" 0 "$D" main
contains "and sum to 45" "45 lines changed in 3 files"
contains "lock and binary files are left out" "2 generated or binary files left out"
contains "the largest file comes first" "  30	code.ts"
expect "over the limit fails" 1 "$D" main --max 40
contains "and says to split" "split the change"
expect "an excluded glob does not count" 0 "$D" main --max 40 --exclude '*.ts'
contains "and is reported" "5 lines changed in 1 files"
mkdir sub && cd sub && expect "runs from a subfolder" 0 "$D" main
contains "with the same count" "45 lines changed"
cd / && expect "outside git is a usage error" 64 "$D"

done_testing
