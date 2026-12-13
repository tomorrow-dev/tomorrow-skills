#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

D=$(dirname "$SM")/../src/tomorrow-skills/skills/verify/scripts/diff-after-agent.sh

sandbox
git config user.email t@t && git config user.name t
mkdir -p src/api docs
echo a >src/api/a.ts && git add -A && git commit -q -m "chore: base"
base=$(git rev-parse HEAD)
expect "no base is a usage error" 64 "$D"
expect "an unknown base is a usage error" 64 "$D" nope
expect "an empty diff fails" 1 "$D" "$base"
contains "and says so" "no change since"
echo b >src/api/b.ts
expect "an untracked file counts" 0 "$D" "$base" src/api
echo c >>src/api/a.ts && git add -A && git commit -q -m "feat: c"
expect "committed changes count" 0 "$D" "$base" src/api/
echo d >docs/x.md
expect "a file outside the scope fails" 2 "$D" "$base" src/api
contains "and names it" "docs/x.md"
expect "without paths any change passes" 0 "$D" "$base"
cd / && expect "outside git is a usage error" 64 "$D" HEAD

done_testing
