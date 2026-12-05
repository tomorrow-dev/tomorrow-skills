#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

# A repository set up under senior-mode, the name before 2.0.0.
sandbox
mkdir .senior-mode
printf '#!/bin/sh\necho fine\n' >.senior-mode/check
chmod +x .senior-mode/check
echo "token = x # senior-mode: allow-secret" >config.txt
git add .senior-mode config.txt
# shellcheck disable=SC2016 # a literal hook, as senior-mode setup wrote it
printf '#!/bin/sh\n# senior-mode hook, written by `senior-mode setup`.\nexec senior-mode hook pre-push "$@"\n' >.git/hooks/pre-push
printf '#!/bin/sh\necho mine\n' >.git/hooks/commit-msg
mkdir -p .github/workflows && touch .github/workflows/senior-mode.yml

expect "check refuses the old folder" 1 "$SM" check
contains "it says to migrate" "tomorrow-skills migrate"
expect "protected refuses it too" 1 "$SM" protected

expect "migrate succeeds" 0 "$SM" migrate
contains "it names the old workflow" ".github/workflows/senior-mode.yml"
expect "the folder is renamed" 0 test -x .tomorrow-skills/check
expect "the old folder is gone" 1 test -e .senior-mode
expect "the rename is staged" 0 git ls-files --error-unmatch .tomorrow-skills/check
expect "the old hook is written again" 0 grep -q '^# tomorrow-skills hook' .git/hooks/pre-push
expect "a hook of the project's own is kept" 0 grep -q 'echo mine' .git/hooks/commit-msg
expect "the allow marker is renamed" 0 grep -q 'tomorrow-skills: allow-secret' config.txt
expect "check runs the moved checks" 0 "$SM" check
expect "migrate twice is harmless" 0 "$SM" migrate
contains "the workflow note stays until it is deleted" "devops apply"

sandbox
expect "a fresh repository has nothing to migrate" 0 "$SM" migrate
contains "it says so" "nothing to migrate"

sandbox
mkdir .senior-mode .tomorrow-skills
expect "both folders stop migrate" 1 "$SM" migrate
expect "check runs when the new folder exists" 1 "$SM" check
contains "on the new folder's terms" "no check found"

done_testing
