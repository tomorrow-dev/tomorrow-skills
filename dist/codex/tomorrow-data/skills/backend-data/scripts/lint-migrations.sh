#!/usr/bin/env bash
# lint-migrations.sh [--base <ref>] [<file.sql>...]
# Lints SQL migrations: squawk (locks, rewrites, unsafe drops and renames; .squawk.toml is honoured), and
# Supabase file names (YYYYMMDDHHmmss_name.sql, one file per timestamp). Files: the ones given; else with
# --base, the migrations added or changed since <ref>, where editing one that exists at <ref> is a finding;
# else every migration. Folders: $MIGRATIONS_DIRS, else supabase/migrations migrations db/migrations
# prisma/migrations drizzle.
# Exit: 0 clean; 1 findings; 2 usage or not git; 3 squawk missing or failed (unassessed; names still checked).
set -uo pipefail

usage() { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; }
base="" files=()
while [ $# -gt 0 ]; do
  case "$1" in
    -h | --help) usage; exit 0 ;;
    --base) [ $# -ge 2 ] || { usage >&2; exit 2; }; base=$2; shift 2 ;;
    -*) usage >&2; exit 2 ;;
    *) [ -f "$1" ] || { echo "no such file: $1" >&2; exit 2; }
       files+=("$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"); shift ;;
  esac
done
root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "not a git repository" >&2; exit 2; }
cd "$root" || exit 2
read -r -a dirs <<<"${MIGRATIONS_DIRS:-supabase/migrations migrations db/migrations prisma/migrations drizzle}"

in_dirs() {
  local d
  [[ $1 == *.sql ]] || return 1
  for d in "${dirs[@]}"; do [[ $1 == "$d"/* ]] && return 0; done
  return 1
}

findings=0
if [ ${#files[@]} -eq 0 ] && [ -n "$base" ]; then
  git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "unknown base: $base" >&2; exit 2; }
  while IFS=$'\t' read -r status path; do
    in_dirs "$path" || continue
    if [ "$status" = M ]; then
      echo "$path: edits a migration that exists at $base; applied migrations are history, write a new one"
      findings=1
    fi
    [ -f "$path" ] && files+=("$path")
  done < <(git diff --no-renames --name-status "$base" -- ; git ls-files --others --exclude-standard | sed 's/^/A\t/')
elif [ ${#files[@]} -eq 0 ]; then
  for d in "${dirs[@]}"; do
    [ -d "$d" ] && while IFS= read -r f; do files+=("$f"); done < <(find "$d" -name '*.sql' | sort)
  done
fi

# Supabase names: the CLI orders and records migrations by the 14-digit UTC timestamp
for f in "${files[@]}"; do
  [[ $f == *supabase/migrations/* ]] || continue
  [[ $(basename "$f") =~ ^[0-9]{14}_[a-z0-9_-]+\.sql$ ]] && continue
  echo "$f: Supabase migrations are named YYYYMMDDHHmmss_short_name.sql (supabase migration new <name>)"
  findings=1
done
if [ -d supabase/migrations ]; then
  dup=$(find supabase/migrations -maxdepth 1 -name '*.sql' -exec basename {} \; | grep -oE '^[0-9]{14}' | sort | uniq -d)
  [ -z "$dup" ] || { echo "supabase/migrations: two files share the timestamp $dup"; findings=1; }
fi

if [ ${#files[@]} -eq 0 ]; then
  echo "no migration to lint${base:+ since $base}"
  exit "$findings"
fi
if ! command -v squawk >/dev/null; then
  echo "squawk not installed, skipped: migration safety unassessed (https://squawkhq.com, npm i -D squawk-cli)"
  [ "$findings" -eq 1 ] && exit 1
  exit 3
fi
squawk "${files[@]}"
case $? in
  0) [ "$findings" -eq 0 ] && echo "no finding (squawk, ${#files[@]} migration files${base:+ since $base})"; exit "$findings" ;;
  1) exit 1 ;;
  *) echo "squawk failed: migration safety unassessed"; [ "$findings" -eq 1 ] && exit 1; exit 3 ;;
esac
