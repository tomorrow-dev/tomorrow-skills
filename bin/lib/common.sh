# shellcheck shell=bash
# Shared helpers. Definitions only: the entry point runs the commands.

VERSION=2.0.0 # x-release-please-version

die() {
  echo "tomorrow-skills: $*" >&2
  exit 1
}

# The root of the git repository the command runs in, or the current directory outside one.
repo_root() {
  git rev-parse --show-toplevel 2>/dev/null || pwd
}
