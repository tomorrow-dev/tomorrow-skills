#!/usr/bin/env bash
# check-rls.sh [--db-url <url>] [--schemas <a,b>]
# Runs check-rls.sql with psql and lists Row Level Security problems in the exposed schemas (default
# public): tables without RLS, risky policies, views that bypass RLS, security definer functions without a
# fixed search_path (errors); missing policies, unwrapped auth calls, unindexed policy columns (warnings).
# The database: --db-url, else $DATABASE_URL, else $SUPABASE_DB_URL (local Supabase:
# postgresql://postgres:postgres@127.0.0.1:54322/postgres).
# Exit: 0 no error (warnings printed); 1 errors; 2 usage; 3 psql missing or database unreachable (unassessed).
set -uo pipefail

usage() { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; }
url=${DATABASE_URL:-${SUPABASE_DB_URL:-}} schemas=public
while [ $# -gt 0 ]; do
  case "$1" in
    -h | --help) usage; exit 0 ;;
    --db-url) [ $# -ge 2 ] || { usage >&2; exit 2; }; url=$2; shift 2 ;;
    --schemas) [ $# -ge 2 ] && [[ $2 =~ ^[A-Za-z_][A-Za-z0-9_]*(,[A-Za-z_][A-Za-z0-9_]*)*$ ]] || { usage >&2; exit 2; }
      schemas=$2; shift 2 ;;
    *) usage >&2; exit 2 ;;
  esac
done
[ -n "$url" ] || { echo "no database: pass --db-url or set DATABASE_URL" >&2; exit 2; }
if ! command -v psql >/dev/null; then
  echo "psql not installed, skipped: RLS unassessed (install the Postgres client)"
  exit 3
fi
sql="$(cd "$(dirname "$0")" && pwd)/check-rls.sql"
if ! out=$(psql "$url" -X -q -A -t -F '|' -v ON_ERROR_STOP=1 -v schemas="$schemas" -f "$sql" 2>&1); then
  echo "$out"
  echo "psql failed: RLS unassessed"
  exit 3
fi
errors=$(grep -c '^error|' <<<"$out")
warns=$(grep -c '^warn|' <<<"$out")
[ -z "$out" ] || echo "$out"
echo "$errors errors, $warns warnings (schemas: $schemas)"
[ "$errors" -eq 0 ]
