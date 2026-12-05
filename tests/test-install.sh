#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

sandbox
cp -R "$(dirname "$SM")" bin
mkdir -p dist/opencode/tomorrow-skills/skills/frame dist/opencode/tomorrow-skills/command dist/codex/tomorrow-skills/skills/frame
touch dist/opencode/tomorrow-skills/command/frame.md
export HOME=$PWD/home XDG_CONFIG_HOME='' CODEX_HOME='' XDG_BIN_HOME=''

expect "install opencode" 0 bin/tomorrow-skills install opencode
contains "says when the CLI's directory is not on the PATH" "is not on your PATH"
expect "links the skill" 0 test -L home/.config/opencode/skills/frame
expect "links the command" 0 test -L home/.config/opencode/command/frame.md
expect "links the CLI onto the PATH" 0 test -L home/.local/bin/tomorrow-skills
expect "the linked CLI runs" 0 home/.local/bin/tomorrow-skills version
expect "install is idempotent" 0 bin/tomorrow-skills install opencode

mkdir -p home/.codex/skills/frame
expect "install codex keeps a real directory" 0 bin/tomorrow-skills install codex
contains "and says so" "skip"
expect "the directory is untouched" 1 test -L home/.codex/skills/frame

mkdir proj && cd proj || exit 1
expect "install codex --project" 0 ../bin/tomorrow-skills install codex --project
expect "links into the project" 0 test -L .codex/skills/frame
expect "an unknown harness fails" 1 ../bin/tomorrow-skills install vim

done_testing
