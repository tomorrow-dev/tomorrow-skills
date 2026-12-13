#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

S=$(dirname "$SM")/../src/tomorrow-skills/skills/debug/scripts
B=$S/bisect-run.sh
P=$S/find-polluter.sh

# bisect-run.sh
sandbox
git config user.email t@t && git config user.name t
echo 1 >v && git add -A && git commit -q -m "chore: v1"
good=$(git rev-parse HEAD)
for i in 2 3 4; do echo "$i" >v && git add -A && git commit -q -m "feat: v$i"; done
echo 0 >v && git add -A && git commit -q -m "feat: the bad one"
bad1=$(git rev-parse --short HEAD)
for i in 6 7; do echo "x$i" >"f$i" && git add -A && git commit -q -m "feat: f$i"; done
head=$(git rev-parse HEAD)
# shellcheck disable=SC2016 # expanded by the oracle's shell, not here
is_good='test "$(cat v)" != 0' skips='v=$(cat v); [ "$v" = 1 ] && exit 0; [ -f f7 ] && exit 1; exit 125'
expect "--help exits 0" 0 "$B" --help
expect "no command is a usage error" 64 "$B" "$good"
expect "no good commit is a usage error" 64 "$B" -- true
expect "an unknown commit is a usage error" 64 "$B" nope -- true
expect "finds the first bad commit" 0 "$B" "$good" -- "$is_good"
contains "and names it" "$bad1"
contains "with its subject" "the bad one"
if [ "$(git rev-parse HEAD)" = "$head" ] && [ "$(git worktree list | wc -l)" -eq 1 ] && [ ! -e .git/BISECT_LOG ]; then
  echo "ok    the branch, worktrees and bisect state are left untouched"
else
  echo "FAIL  bisect left state behind"; FAILS=$((FAILS + 1))
fi
expect "a command that passes on bad does not separate them" 2 "$B" "$good" -- true
contains "and says so" "does not separate"
expect "a command that fails on good does not separate them" 2 "$B" "$good" -- false
expect "an explicit bad commit works" 0 "$B" "$good" "$bad1" -- "$is_good"
expect "exit 125 everywhere in between leaves no single commit" 1 "$B" "$good" -- "$skips"
expect "--here finds it too" 0 "$B" --here "$good" -- "$is_good"
if [ "$(git symbolic-ref -q --short HEAD)" = "$(git branch --show-current)" ] && [ "$(git rev-parse HEAD)" = "$head" ] && [ ! -e .git/BISECT_LOG ]; then
  echo "ok    --here returns to the branch"
else
  echo "FAIL  --here left HEAD elsewhere"; FAILS=$((FAILS + 1))
fi
expect "--here returns to the branch after a refused oracle" 2 "$B" --here "$good" -- true
expect "  and HEAD is back" 0 test "$(git rev-parse HEAD)" = "$head" -a -n "$(git branch --show-current)"
echo y >>v
expect "--here refuses tracked changes" 64 "$B" --here "$good" -- true
git checkout -q -- v
git checkout -q -b side "$good" && echo s >s && git add -A && git commit -q -m "feat: side"
side=$(git rev-parse HEAD)
git checkout -q -
expect "a good commit that is not an ancestor is a usage error" 64 "$B" "$side" -- true
cd / && expect "outside git is a usage error" 64 "$B" HEAD -- true

# find-polluter.sh
sandbox
mkdir t
for n in a b c d; do printf 'true\n' >"t/$n.sh"; done
printf 'touch .polluted\n' >t/c.sh
expect "--help exits 0" 0 "$P" --help
expect "no candidate is a usage error" 64 "$P" --run 'sh {}' --creates .polluted
expect "a run without {} is a usage error" 64 "$P" --run 'sh' --creates .polluted t/a.sh
expect "finds the file a test creates" 0 "$P" --run 'sh {}' --creates .polluted t/a.sh t/b.sh t/c.sh t/d.sh
contains "and names it" "polluter: t/c.sh"
expect "the artifact already there is refused" 2 "$P" --run 'sh {}' --creates .polluted t/a.sh
rm .polluted
expect "no polluter among clean tests" 1 "$P" --run 'sh {}' --creates .polluted t/a.sh t/b.sh t/d.sh
printf 'echo dirty >state\n' >t/b.sh
printf 'test ! -s state\n' >victim.sh
expect "finds the test that breaks the victim" 0 "$P" --run 'sh {}' --check 'sh victim.sh' t/a.sh t/b.sh t/d.sh
contains "and names it" "polluter: t/b.sh"
expect "a victim failing alone is not pollution" 2 "$P" --run 'sh {}' --check 'sh victim.sh' t/a.sh
rm state
mkdir "t/with space" && printf 'exit 1\n' >"t/with space/e.sh"
expect "without a check, the run's exit code decides, and paths keep their spaces" 0 "$P" --run 'sh {}' t/a.sh "t/with space/e.sh"
contains "and names it" "polluter: t/with space/e.sh"

done_testing
