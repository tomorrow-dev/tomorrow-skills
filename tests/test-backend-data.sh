#!/usr/bin/env bash
# The backend-data hub's scripts, with fake squawk and psql.
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

H=$(dirname "$SM")/../src/tomorrow-data/skills/backend-data/scripts
L=$H/lint-migrations.sh
C=$H/check-rls.sh
LOG=$(mktemp)
DIRS+=("$LOG")
export LOG

sandbox
git config user.email t@t && git config user.name t
mkdir -p fake supabase/migrations
export PATH=$PWD/fake:/usr/bin:/bin
echo "create table a (id bigint);" >supabase/migrations/20261201000000_create_a.sql
git add -A && git commit -q -m "chore: base"
base=$(git rev-parse HEAD)

# lint-migrations: usage, names, edits, a missing squawk
expect "lint: --help exits 0" 0 "$L" --help
expect "lint: an unknown flag is a usage error" 2 "$L" --nope
expect "lint: a missing file is a usage error" 2 "$L" nope.sql
expect "lint: an unknown base is a usage error" 2 "$L" --base nope
expect "lint: no squawk: unassessed" 3 "$L"
contains "lint: and says so" "migration safety unassessed"
expect "lint: nothing changed since the base" 0 "$L" --base "$base"
contains "lint: says there is nothing to lint" "no migration to lint since"
echo "create table b (id bigint);" >supabase/migrations/create_b.sql
expect "lint: a badly named Supabase migration fails" 1 "$L" --base "$base"
contains "lint: names the expected format" "YYYYMMDDHHmmss_short_name.sql"
mv supabase/migrations/create_b.sql supabase/migrations/20261201000000_create_b.sql
expect "lint: two files with one timestamp fail" 1 "$L" --base "$base"
contains "lint: names the timestamp" "20261201000000"
mv supabase/migrations/20261201000000_create_b.sql supabase/migrations/20261202000000_create_b.sql
expect "lint: a well named new migration, no squawk: unassessed" 3 "$L" --base "$base"
echo "alter table a add column x int;" >>supabase/migrations/20261201000000_create_a.sql
expect "lint: an edited applied migration fails" 1 "$L" --base "$base"
contains "lint: and says to write a new one" "write a new one"
git checkout -q supabase/migrations/20261201000000_create_a.sql

# squawk: exits $SQUAWK_EXIT and logs its arguments
cat >fake/squawk <<'SH'
#!/bin/sh
echo "squawk $*" >>"$LOG"
exit "${SQUAWK_EXIT:-0}"
SH
chmod +x fake/squawk
: >"$LOG"
expect "lint: squawk clean passes" 0 "$L" --base "$base"
expect "lint: only the new migration is linted" 0 grep -q "squawk supabase/migrations/20261202000000_create_b.sql$" "$LOG"
expect "lint: squawk findings fail" 1 env SQUAWK_EXIT=1 "$L" --base "$base"
expect "lint: a squawk crash is unassessed" 3 env SQUAWK_EXIT=101 "$L" --base "$base"
mkdir -p db/migrations && echo "select 1;" >db/migrations/001_x.sql
: >"$LOG"
expect "lint: every migration folder without a base" 0 "$L"
expect "lint: db/migrations is linted too" 0 grep -q "db/migrations/001_x.sql" "$LOG"
expect "lint: MIGRATIONS_DIRS narrows the folders" 0 env MIGRATIONS_DIRS=db/migrations "$L"
expect "lint: so only that folder" 0 grep -q "squawk db/migrations/001_x.sql$" "$LOG"
: >"$LOG"
expect "lint: a given file" 0 "$L" db/migrations/001_x.sql
expect "lint: is passed as is" 0 grep -q "001_x.sql" "$LOG"
cd / && expect "lint: outside git is a usage error" 2 "$L"
cd - >/dev/null || exit 1

# check-rls: psql prints $PSQL_OUT and exits $PSQL_EXIT
expect "rls: --help exits 0" 0 "$C" --help
expect "rls: no database is a usage error" 2 env -u DATABASE_URL -u SUPABASE_DB_URL "$C"
expect "rls: a bad schema list is a usage error" 2 "$C" --db-url postgres://x --schemas "public;drop"
expect "rls: no psql: unassessed" 3 "$C" --db-url postgres://x
contains "rls: and says so" "RLS unassessed"
cat >fake/psql <<'SH'
#!/bin/sh
echo "psql $*" >>"$LOG"
[ -n "${PSQL_OUT:-}" ] && printf '%s\n' "$PSQL_OUT"
exit "${PSQL_EXIT:-0}"
SH
chmod +x fake/psql
: >"$LOG"
expect "rls: a clean database passes" 0 "$C" --db-url postgres://x --schemas public,api
contains "rls: counts nothing" "0 errors, 0 warnings (schemas: public,api)"
expect "rls: the schemas reach the SQL" 0 grep -q -- "-v schemas=public,api" "$LOG"
expect "rls: the SQL file is run" 0 grep -q "check-rls.sql" "$LOG"
expect "rls: warnings alone pass" 0 env PSQL_OUT="warn|rls_no_policy|public.x|..." "$C" --db-url postgres://x
contains "rls: and are printed" "warn|rls_no_policy|public.x"
expect "rls: an error row fails" 1 env PSQL_OUT="error|rls_disabled|public.todos|RLS is off" "$C" --db-url postgres://x
contains "rls: and is counted" "1 errors, 0 warnings"
expect "rls: DATABASE_URL is read" 0 env DATABASE_URL=postgres://y "$C"
expect "rls: an unreachable database is unassessed" 3 env PSQL_EXIT=2 PSQL_OUT="connection refused" "$C" --db-url postgres://x
contains "rls: and says so" "psql failed: RLS unassessed"

done_testing
