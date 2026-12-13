#!/usr/bin/env bash
# detect-test-runner.sh [dir]
# Prints one line per test runner found in <dir> (default: the current directory), tab-separated:
#   <runner>  <full-suite command>  <one-file command, with <file> to fill>
# Reads package.json, lockfiles and config files; runs nothing. The project's own instruction file or
# .tomorrow-skills/check wins over this guess.
# Exit: 0 at least one runner found; 1 none found; 64 usage error.
set -uo pipefail

usage() { sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; esac
[ $# -le 1 ] || { usage >&2; exit 64; }
dir=${1:-.}
[ -d "$dir" ] || { echo "not a directory: $dir" >&2; exit 64; }
cd "$dir" || exit 64

found=0
emit() { printf '%s\t%s\t%s\n' "$1" "$2" "$3"; found=1; }
has_dep() { [ -f package.json ] && grep -qE "\"$1\"[[:space:]]*:" package.json; }
has_file() { local f; for f in "$@"; do [ -e "$f" ] && return 0; done; return 1; }

if [ -f pnpm-lock.yaml ]; then x="pnpm exec"
elif [ -f yarn.lock ]; then x="yarn"
elif [ -f bun.lockb ] || [ -f bun.lock ]; then x="bunx"
else x="npx"; fi

if has_dep vitest || has_file vitest.config.ts vitest.config.mts vitest.config.js vitest.config.mjs; then
  emit vitest "$x vitest run" "$x vitest run <file>"
fi
if has_dep jest || has_file jest.config.js jest.config.ts jest.config.mjs jest.config.cjs; then
  emit jest "$x jest --ci" "$x jest <file>"
fi
if has_dep @playwright/test || has_file playwright.config.ts playwright.config.js playwright.config.mjs; then
  emit playwright "$x playwright test" "$x playwright test <file>"
fi
if has_dep cypress || has_file cypress.config.ts cypress.config.js; then
  emit cypress "$x cypress run" "$x cypress run --spec <file>"
fi
if has_dep mocha || has_file .mocharc.json .mocharc.js .mocharc.yml; then
  emit mocha "$x mocha" "$x mocha <file>"
fi
if has_file pytest.ini conftest.py || { [ -f pyproject.toml ] && grep -q '\[tool.pytest' pyproject.toml; } ||
  { [ -f setup.cfg ] && grep -q '\[tool:pytest\]' setup.cfg; }; then
  emit pytest "pytest -q" "pytest <file>"
fi
if [ -f Cargo.toml ]; then
  if command -v cargo-nextest >/dev/null 2>&1; then
    emit cargo "cargo nextest run && cargo test --doc" "cargo test --test <name>"
  else
    emit cargo "cargo test --all-targets" "cargo test --test <name>"
  fi
fi
if [ -f go.mod ]; then
  emit go "go test ./..." "go test ./<package>"
fi
if [ -d supabase/tests ]; then
  emit pgtap "supabase test db" "supabase test db"
fi

[ "$found" -eq 1 ] && exit 0
echo "no test runner found in $(pwd)" >&2
exit 1
