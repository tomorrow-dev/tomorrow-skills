#!/usr/bin/env bash
# mutate-diff.sh <base> [--dry-run]
# Mutation testing on the source files changed since <base> (committed and uncommitted; tests excluded):
# StrykerJS (stryker run --mutate <files> --incremental) for JS/TS, cargo-mutants (--in-diff) for Rust.
# --dry-run prints the command(s) instead of running them.
# Exit: 0 every tool passes; 1 one fails (score under break, or surviving mutants);
#       3 nothing to mutate, or no mutation tool installed for the changed files; 64 usage error.
set -uo pipefail

usage() { sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; "" | -*) usage >&2; exit 64 ;; esac
base=$1
shift
dry=0
case "${1:-}" in --dry-run) dry=1; shift ;; "") ;; *) usage >&2; exit 64 ;; esac
[ $# -eq 0 ] || { usage >&2; exit 64; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repository" >&2; exit 64; }
git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "unknown base: $base" >&2; exit 64; }
cd "$(git rev-parse --show-toplevel)" || exit 64

is_test='(^|/)(__tests__|tests?|e2e|spec)/|\.(test|spec)\.[A-Za-z]+$|_test\.[A-Za-z]+$|\.d\.ts$'
changed=$({ git diff --name-only --diff-filter=ACMR "$base" --; git ls-files --others --exclude-standard; } |
  sort -u | grep -vE "$is_test")
js=$(grep -E '\.(js|jsx|ts|tsx|mjs|cjs|vue|svelte)$' <<<"$changed" | while IFS= read -r f; do [ -f "$f" ] && echo "$f"; done)
rs=$(grep -E '\.rs$' <<<"$changed" | while IFS= read -r f; do [ -f "$f" ] && echo "$f"; done)

if [ -z "$js" ] && [ -z "$rs" ]; then
  echo "skip: no changed JS/TS or Rust source file since $base"
  exit 3
fi

if [ -f pnpm-lock.yaml ]; then x="pnpm exec"
elif [ -f yarn.lock ]; then x="yarn"
elif [ -f bun.lockb ] || [ -f bun.lock ]; then x="bunx"
else x="npx"; fi

ran=0 status=0
run() {
  ran=1
  if [ "$dry" -eq 1 ]; then echo "$*"; return 0; fi
  echo "+ $*"
  bash -c "$*" || status=1
}

if [ -n "$js" ]; then
  if grep -qE '"@stryker-mutator/core"' package.json 2>/dev/null || ls stryker.config.* stryker.conf.* >/dev/null 2>&1; then
    run "$x stryker run --incremental --mutate $(paste -sd, - <<<"$js")"
  else
    echo "skip: JS/TS files changed but StrykerJS is not set up (@stryker-mutator/core): $(paste -sd' ' - <<<"$js")"
  fi
fi
if [ -n "$rs" ]; then
  if [ "$dry" -eq 1 ] || cargo mutants --version >/dev/null 2>&1; then
    diff_file=$(mktemp)
    trap 'rm -f "$diff_file"' EXIT
    git diff "$base" -- '*.rs' >"$diff_file"
    git ls-files --others --exclude-standard -- '*.rs' | while IFS= read -r f; do
      git diff --no-index -- /dev/null "$f" >>"$diff_file"
    done
    run "cargo mutants --in-diff $diff_file"
  else
    echo "skip: Rust files changed but cargo-mutants is not installed (cargo install --locked cargo-mutants)"
  fi
fi

[ "$ran" -eq 1 ] || exit 3
[ "$status" -eq 0 ] && { [ "$dry" -eq 1 ] || echo "ok: mutation testing passes on the diff since $base"; exit 0; }
echo "FAIL: mutation testing reports survivors or a score under the break threshold"
exit 1
