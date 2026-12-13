#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

B=$(dirname "$SM")/../src/tomorrow-skills/skills/commit/scripts/bisect-check.sh

sandbox
git config user.email t@t && git config user.name t
echo a >a && git add -A && git commit -q -m "chore: base"
base=$(git rev-parse HEAD)
expect "no base is a usage error" 64 "$B"
expect "--help exits 0" 0 "$B" --help
expect "an unknown base is a usage error" 64 "$B" nope
expect "no command and no project check is a usage error" 64 "$B" "$base"
expect "an empty range passes" 0 "$B" "$base" true
echo b >b && git add -A && git commit -q -m "feat: add b"
echo x >broken && git add -A && git commit -q -m "feat: break the build"
git rm -q broken && git commit -q -m "fix: unbreak"
head=$(git rev-parse HEAD)
expect "a broken middle commit fails" 1 "$B" "$base" test ! -f broken
contains "and names it" "break the build"
if [ "$(git worktree list | wc -l)" -eq 1 ]; then
  echo "ok    the throwaway worktree is removed after a failure"
else
  echo "FAIL  a worktree was left behind"; FAILS=$((FAILS + 1))
fi
expect "a clean range passes" 0 "$B" "$base" test -f a
if [ "$(git rev-parse HEAD)" = "$head" ] && [ -z "$(git status --porcelain)" ]; then
  echo "ok    the branch is left untouched"
else
  echo "FAIL  the branch moved"; FAILS=$((FAILS + 1))
fi
mkdir .tomorrow-skills && printf '#!/bin/sh\ntest -f b\n' >.tomorrow-skills/check && chmod +x .tomorrow-skills/check
git add -A && git commit -q -m "chore: add check"
expect "the project check is the default" 0 "$B" "$head"
# shellcheck disable=SC2016 # expanded by the rebase's shell, not here
expect "the command sees no GIT_DIR from the rebase" 0 "$B" "$base" 'git -C "$(mktemp -d)" init -q'
expect "so it cannot turn the repository bare" 1 test "$(git config core.bare)" = true
git checkout -q -b side "$base" && echo s >s && git add -A && git commit -q -m "feat: side"
side=$(git rev-parse HEAD)
git checkout -q -
expect "a base that is not an ancestor of HEAD is a usage error" 64 "$B" "$side" true
cd / && expect "outside git is a usage error" 64 "$B" HEAD

done_testing
