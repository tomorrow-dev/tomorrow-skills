# Row Level Security

Read when a table is reachable by end users through the database API (Supabase, PostgREST, Hasura,
Postgres roles per tenant), or when adding, changing or debugging a policy.

Sources (read 2026-12-13): Postgres docs "Row Security Policies" and `CREATE POLICY`
<https://www.postgresql.org/docs/current/ddl-rowsecurity.html>; Supabase "Row Level Security" and its
performance section <https://supabase.com/docs/guides/database/postgres/row-level-security>; Supabase
"Database: create migration" prompt; supabase/agent-skills. Supabase specifics (`auth.uid()`, keys,
clients) are in `references/stack-supabase.md`; tests of policies are the `testing` hub's.

## 1. What RLS is

A policy is a `where` clause Postgres adds to every query on the table for the roles it names. With RLS
enabled and no policy, every row is hidden from every role except the owner and roles with `bypassrls`.
It is authorisation code: a wrong `using` leaks every tenant's rows, and nothing in the application
notices.

- `using (...)`: which existing rows a `select`, `update` or `delete` can see.
- `with check (...)`: what an `insert` or `update` may write. For `update` without `with check`, Postgres
  reuses `using`; write both anyway so the intent is explicit.
- Permissive policies (default) are OR-ed together; `as restrictive` policies are AND-ed on top. Use a
  restrictive policy for a rule that must hold whatever else allows (tenant isolation, `deleted_at is
  null`).
- The table owner bypasses RLS unless `alter table ... force row level security`.

## 2. Rules

1. **Enable RLS on every table in an exposed schema, in the migration that creates it.** Public
   reference data gets RLS plus a `select ... using (true)` policy, so the decision is visible.
2. **One policy per operation and role**, never `for all`, each with a `to` clause. Name it for what it
   allows (`"orders: member selects"`) and comment why.
3. **Functions evaluated once**: wrap row-independent calls in a subselect, `(select auth.uid())`,
   `(select current_setting('app.tenant_id'))`, so the planner computes them once per statement.
4. **Index every column a policy filters on**, leading a btree; a policy on an unindexed column turns
   every query into a sequential scan.
5. **Cross-table checks through a `security definer` function** in a non-exposed schema, with
   `set search_path = ''`, schema-qualified names, `stable`, and `execute` revoked from roles that do not
   need it. A subquery into a table that has its own policies multiplies the cost and can recurse.
6. **Claims the user cannot write**: roles and tenant ids from server-set claims or a membership table,
   never from user-editable metadata.
7. **No null escape hatch**: `or auth.uid() is null` (or any "no user means allowed") opens the table to
   anonymous requests.
8. **Views and functions**: views `with (security_invoker = true)` (15+), else they read as their owner;
   materialized views have no RLS and stay out of exposed schemas.

## 3. Multi-tenant patterns

| Pattern | Policy | Note |
|---|---|---|
| Owner only | `user_id = (select auth.uid())` | Index `user_id` |
| Tenant membership | `org_id in (select private.user_org_ids())` | Function `security definer`, index `(org_id)` and `memberships (user_id, org_id)` |
| Role within tenant | `exists (select 1 from private.member_role(org_id) r where r in ('admin','owner'))` | Writes by admins only; reads by members |
| Tenant from the connection | `tenant_id = (select current_setting('app.tenant_id')::uuid)` | Without Supabase: the app runs `set local app.tenant_id` in each transaction |

## 4. Checking the database

`scripts/check-rls.sh` runs `scripts/check-rls.sql` with `psql` against a database URL and lists:

| Level | Problem | Meaning |
|---|---|---|
| error | `rls_disabled` | A table in an exposed schema without RLS: open to the API |
| error | `policy_user_metadata` | A policy reads user-editable metadata |
| error | `policy_null_uid` | A policy allows rows when there is no user |
| error | `view_not_invoker` | A view in an exposed schema that bypasses RLS |
| error | `definer_search_path` | A `security definer` function without a fixed `search_path` |
| warn | `rls_no_policy` | RLS on, no policy: denies everything (fine for server-only tables, else a missing policy) |
| warn | `policy_to_public` | A policy without a `to` role |
| warn | `policy_per_row_call` | `auth.uid()` or `auth.jwt()` not wrapped in `(select ...)` |
| warn | `policy_column_unindexed` | A column a policy filters on leads no index |
| warn | `definer_exposed` | A `security definer` function in an exposed schema (callable through the API) |
| warn | `matview_exposed` | A materialized view in an exposed schema |

Exit 1 on any error row, 0 with warnings printed, 3 when `psql` is missing or the database is
unreachable (unassessed), 2 on a usage error. Exposed schemas default to `public`; pass `--schemas
public,api`.

## 5. Debugging "it returns nothing"

An empty result under RLS is a policy question, not a reason to disable RLS:

1. Which role ran the query? (`anon` because the client lost the session? the service role in a
   test, so it proves nothing?)
2. Is there a policy for that operation and role? (`select * from pg_policies where tablename = 'x'`)
3. Does its expression hold for that user? Reproduce as the user: `set local role authenticated; set
   local request.jwt.claims = '{"sub":"<uuid>","role":"authenticated"}';` inside a transaction, then the
   query.
4. Fix the policy, add a test as owner, other user and anon, and keep RLS on.

## 6. Red flags

- `alter table ... disable row level security` anywhere in a migration.
- `create policy ... for all ... using (true)` on a table with user data.
- A policy added in a later migration than its table.
- The service role key used to "make it work" from a client or a test.
- A policy that joins to a large table without an index or a definer function.
