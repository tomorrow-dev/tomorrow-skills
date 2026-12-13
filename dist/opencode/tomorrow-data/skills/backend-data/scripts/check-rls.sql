-- check-rls.sql: Row Level Security problems in the exposed schemas, one row per problem:
--   level | problem | object | detail      (level: error or warn)
-- Run: psql "$DATABASE_URL" -X -A -t -F '|' -v schemas=public,api -f check-rls.sql
-- Or through scripts/check-rls.sh, which turns error rows into exit 1. Postgres 13+; read-only.
\if :{?schemas}
\else
  \set schemas public
\endif

with exposed as (
  select n.oid, n.nspname
  from pg_namespace n
  where n.nspname = any (string_to_array(:'schemas', ','))
),
tables as (
  select c.oid, e.nspname, c.relname, c.relrowsecurity, format('%I.%I', e.nspname, c.relname) as name
  from pg_class c join exposed e on e.oid = c.relnamespace
  where c.relkind in ('r', 'p')
),
pol as (
  select p.*, format('%I.%I', p.schemaname, p.tablename) as tname,
         coalesce(p.qual, '') || ' ' || coalesce(p.with_check, '') as expr
  from pg_policies p
  where p.schemaname = any (string_to_array(:'schemas', ','))
),
problems as (
  select 'error' as level, 'rls_disabled' as problem, t.name as object,
         'RLS is off: every row is reachable through the API' as detail
  from tables t where not t.relrowsecurity
  union all
  select 'warn', 'rls_no_policy', t.name, 'RLS on but no policy: every request is denied (fine for server-only tables)'
  from tables t
  where t.relrowsecurity and not exists (select 1 from pg_policy p where p.polrelid = t.oid)
  union all
  select 'error', 'policy_user_metadata', p.tname || ' / ' || p.policyname,
         'reads user_metadata, which the user can edit; use app_metadata or a table'
  from pol p where p.expr ~* 'user_metadata'
  union all
  select 'error', 'policy_null_uid', p.tname || ' / ' || p.policyname,
         'allows rows when there is no user (auth.uid() is null for every anon request)'
  from pol p where p.expr ~* 'auth\.uid\(\)\s*\)?\s*IS\s+NULL'
  union all
  select 'warn', 'policy_to_public', p.tname || ' / ' || p.policyname,
         'no TO role: applies to every role; name anon or authenticated'
  from pol p where p.roles = '{public}'
  union all
  select 'warn', 'policy_per_row_call', p.tname || ' / ' || p.policyname,
         'auth.uid()/auth.jwt() not wrapped in (select ...): evaluated once per row'
  from pol p
  where regexp_replace(p.expr, 'SELECT\s+auth\.(uid|jwt|role)\(\)', '', 'gi') ~* 'auth\.(uid|jwt|role)\(\)'
  union all
  select distinct 'warn', 'policy_column_unindexed', format('%I.%I.%I', p.schemaname, p.tablename, a.attname),
         'a policy filters on this column and no index starts with it'
  from pol p
  join pg_namespace n on n.nspname = p.schemaname
  join pg_class c on c.relnamespace = n.oid and c.relname = p.tablename
  join pg_attribute a on a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped
  where p.expr ~ ('\m' || a.attname || '\M')
    and not exists (select 1 from pg_index i where i.indrelid = c.oid and i.indkey[0] = a.attnum)
  union all
  select 'error', 'view_not_invoker', format('%I.%I', e.nspname, c.relname),
         'view runs as its owner and bypasses RLS; create it with (security_invoker = true)'
  from pg_class c join exposed e on e.oid = c.relnamespace
  where c.relkind = 'v'
    and not coalesce(c.reloptions::text[] && array['security_invoker=true', 'security_invoker=on', 'security_invoker=1'], false)
  union all
  select 'warn', 'matview_exposed', format('%I.%I', e.nspname, c.relname),
         'materialized views have no RLS; move it out of the exposed schemas'
  from pg_class c join exposed e on e.oid = c.relnamespace
  where c.relkind = 'm'
  union all
  select 'error', 'definer_search_path', format('%I.%I(%s)', n.nspname, f.proname, pg_get_function_identity_arguments(f.oid)),
         'security definer without a fixed search_path; add set search_path = '''''
  from pg_proc f join pg_namespace n on n.oid = f.pronamespace
  where f.prosecdef
    and n.nspname not in ('pg_catalog', 'information_schema', 'auth', 'storage', 'extensions', 'graphql',
      'graphql_public', 'realtime', 'vault', 'supabase_functions', 'pgbouncer', 'net', 'cron', 'pgsodium',
      'pgsodium_masks', 'supabase_migrations', '_realtime', '_analytics')
    and n.nspname not like 'pg\_%'
    and not exists (select 1 from unnest(coalesce(f.proconfig, '{}')) s where s like 'search_path=%')
  union all
  select 'warn', 'definer_exposed', format('%I.%I(%s)', e.nspname, f.proname, pg_get_function_identity_arguments(f.oid)),
         'security definer function callable through the API; move it to a private schema or revoke execute'
  from pg_proc f join exposed e on e.oid = f.pronamespace
  where f.prosecdef
)
select level, problem, object, detail from problems order by level, problem, object;
