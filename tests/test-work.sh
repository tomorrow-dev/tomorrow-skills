#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

D=$(dirname "$SM")/../src/tomorrow-skills/skills/work/scripts/dirty-baseline.sh

sandbox
git config user.email t@t && git config user.name t
echo a >a.txt && echo b >b.txt && git add -A && git commit -q -m "chore: base"
expect "no mode is a usage error" 64 "$D"
expect "help exits 0" 0 "$D" --help
expect "check without a record is a usage error" 64 "$D" check
echo theirs >>a.txt && echo new >u.txt && rm b.txt
expect "save records the dirty files" 0 "$D" save
contains "and counts them" "saved 3"
echo mine >c.txt
expect "own new files do not count" 0 "$D" check
echo more >>a.txt
expect "an altered file fails" 2 "$D" check
contains "and names it" "altered: a.txt"
git checkout -q -- a.txt
expect "a reverted change fails" 2 "$D" check
rm u.txt
expect "a removed untracked file fails" 2 "$D" check
contains "a removed untracked file is named" "removed: u.txt"
expect "a custom record works" 0 "$D" save "$PWD/.rec"
expect "and checks clean" 0 "$D" check "$PWD/.rec"
mkdir -p sub && echo s >sub/s.txt
(cd sub && "$D" save rel.rec >/dev/null)
expect "a relative record is taken from the caller's directory" 0 test -f sub/rel.rec
expect "and does not list itself" 1 grep -q rel.rec sub/rel.rec
(cd sub && expect "and checks clean" 0 "$D" check rel.rec)
cd / && expect "outside git is a usage error" 64 "$D" save

done_testing
