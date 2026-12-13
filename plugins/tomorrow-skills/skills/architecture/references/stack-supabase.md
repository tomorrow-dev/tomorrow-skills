# Stack: Supabase

Shared stack reference (ADR 0038): each hub that declares `supabase` gets this file as
`references/stack-supabase.md`. One section per hub; read the one for the hub you are in.

## Testing

Read when the project has a `supabase/` folder, and above all when it adds or changes an RLS policy,
a function, a trigger or a migration.

Sources: Supabase "Testing your database" (supabase.com/docs/guides/database/testing, re-read 2026-12:
`supabase/tests/database/*.sql`, `supabase test db`, `begin`/`plan`/`finish`/`rollback`), "pgTAP"
extension guide and its "Testing RLS policies" section (supabase.com/docs/guides/database/extensions/pgtap,
read 2026-12); basejump `supabase-test-helpers` (database.dev/basejump/supabase_test_helpers, read
2026-12); pgTAP docs (pgtap.org, 1.3). Supabase CLI 2.x (2026-12).

### Why RLS needs tests

An RLS policy is authorisation code in SQL. A wrong `using` clause leaks every tenant's rows, and nothing
in the application tests notices if they connect with the service role or mock the client. Test each
policy as the roles that will hit it: `anon`, an owner, another authenticated user.

### Layout and command

- Tests live in `supabase/tests/database/*.test.sql` (any `.sql` there runs).
- `supabase start` then `supabase test db` runs them all with pgTAP against the local stack.
- Each file: `begin; select plan(n); … select * from finish(); rollback;`. The rollback keeps tests
  independent; nothing persists.

### Testing a policy as two users

```sql
begin;
select plan(3);

-- two users and a row owned by the first (inserted as postgres, before switching role)
insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'a@test.dev'),
  ('22222222-2222-2222-2222-222222222222', 'b@test.dev');
insert into public.todos (id, user_id, title)
  values (1, '11111111-1111-1111-1111-111111111111', 'A''s todo');

select ok((select relrowsecurity from pg_class where oid = 'public.todos'::regclass), 'RLS is on');

-- act as user B
set local role authenticated;
set local request.jwt.claims = '{"sub": "22222222-2222-2222-2222-222222222222", "role": "authenticated"}';

select is_empty($$ select * from public.todos where id = 1 $$, 'B cannot read A''s todo');
select throws_ok(
  $$ insert into public.todos (user_id, title) values ('11111111-1111-1111-1111-111111111111', 'x') $$,
  '42501', null, 'B cannot insert a todo for A');

select * from finish();
rollback;
```

With basejump's helpers installed (`create extension supabase_test_helpers` via database.dev), the same
reads `select tests.create_supabase_user('a'); select tests.authenticate_as('b');` and
`select tests.rls_enabled('public');` checks every table at once.

### What to cover

- RLS is enabled on every table in exposed schemas (`tests.rls_enabled('public')`, or a query on
  `pg_class.relrowsecurity`).
- For each policy: the owner can, another user cannot, `anon` cannot, for each command it covers
  (`select`, `insert` with `with check`, `update`, `delete`). For `update`, also try to change the
  owner column: the policy's `with check` (or its `using`, which Postgres reuses) must refuse it.
- Functions marked `security definer`: called as a normal user, they still check `auth.uid()`.
- Storage policies on `storage.objects` the same way.

### From application tests

Integration tests that go through `supabase-js` use the anon key and a signed-in test user, never the
service role key, or RLS is bypassed and the test proves nothing about it. Create users with the admin
API in setup, sign in with `signInWithPassword`, and reset with `supabase db reset` between suites
when tests commit data.

## Security

Versions: Supabase CLI 2.x, `@supabase/ssr` 0.x, `@supabase/supabase-js` 2.x, Postgres 15 and 17, checked
2026-12-13. Sources: Supabase docs "Row Level Security", "Securing your API", "Database Advisors", "Server-Side
Auth" <https://supabase.com/docs/guides/database/postgres/row-level-security>; supabase/agent-skills
<https://github.com/supabase/agent-skills>; Postgres docs on `security_invoker` views and `SECURITY
DEFINER` functions; research `skills-veille-2026-12.md` §3.2.

### Keys

- The anon (publishable) key is public by design: it is in every browser. RLS is what protects data.
- The `service_role` (secret) key bypasses RLS. Server only, never in a client component, never behind a
  `NEXT_PUBLIC_` or `EXPO_PUBLIC_` prefix, never in a mobile app. If it reached a client or a commit:
  rotate it in the dashboard, then remove it.
- Server code uses `createServerClient` (`@supabase/ssr`) with the user's cookies, so queries run as the
  user and RLS applies. Reach for a service-role client only for admin jobs, in a server-only module.

### Row Level Security

- RLS enabled on every table in an exposed schema (`public` by default). A table without RLS is readable
  and writable by anyone with the anon key. New table in a migration: `alter table ... enable row level
  security;` in the same migration, with its policies.
- One policy per operation (`select`, `insert`, `update`, `delete`) and role (`to authenticated`).
  `update` states both `using` (which rows) and `with check` (what they may become); Postgres reuses
  `using` when `with check` is absent, so spell it out when the new row may differ.
- Use `(select auth.uid())` in policies (evaluated once per statement), and index the columns policies
  filter on.
- Never base a policy on `auth.jwt() -> 'user_metadata'`: users can edit their own user metadata.
  Roles and tenant ids live in `app_metadata` (server-set) or in a table.
- RLS with no policy denies everything: a feature that "suddenly returns empty" is a missing policy, not
  a reason to disable RLS.

### Views, functions, storage

- Views run as their owner and bypass RLS unless created `with (security_invoker = true)` (Postgres 15+).
- `security definer` functions bypass RLS: keep them out of exposed schemas (a `private` schema), set
  `search_path = ''`, check `auth.uid()` inside, and revoke `execute` from `anon` where not needed.
- Storage buckets are private unless meant public; policies on `storage.objects` scope paths per user
  (`(storage.foldername(name))[1] = (select auth.uid())::text`).
- Realtime and Edge Functions follow the same rules: Edge Functions verify the JWT, and use the service
  key only server-side.

### Auth on the server

- `supabase.auth.getSession()` reads the cookie without revalidating it: do not trust it on the server
  for authorization. Use `getClaims()` (verifies the JWT signature) or `getUser()` (asks the Auth server).
- Email confirmation on, redirect URLs allowlisted in the dashboard, OTP and magic-link expiry short.

### Checks

- `supabase db lint` and the dashboard Security Advisor list tables without RLS, `security definer`
  views and mutable `search_path`.
- Test policies: `supabase test db` with pgTAP, as two users; user B must not read or update user A's
  rows (the RLS form of the IDOR test).

## Backend data

Read when writing a migration under `supabase/migrations/`, a table, a policy, a function, a trigger or a
view, or server code that queries Supabase.

Versions: Supabase CLI 2.x, `@supabase/ssr` 0.x, `@supabase/supabase-js` 2.x, Postgres 15 and 17,
checked 2026-12-13. Sources (read 2026-12-13): Supabase "Database: create migration" prompt
<https://supabase.com/docs/guides/getting-started/ai-prompts/database-create-migration>; "Row Level
Security" and "RLS performance" <https://supabase.com/docs/guides/database/postgres/row-level-security>;
supabase/agent-skills <https://github.com/supabase/agent-skills>; Supabase CLI reference (`migration new`,
`db diff`, `db push`, `db lint`, `db reset`).

### Migrations

- One file per change in `supabase/migrations/`, named `YYYYMMDDHHmmss_short_description.sql` in UTC
  (`20261213093000_create_todos.sql`). `supabase migration new create_todos` writes the name for you.
  `scripts/lint-migrations.sh` refuses any other name, two files with the same timestamp, and an edit to a
  migration that already exists on the base branch.
- A migration that reached any shared environment is history: never edit it, write the next one. The
  CLI records applied versions in `supabase_migrations.schema_migrations` and will not re-run an edited
  file, so the edit silently diverges between databases.
- Start with a header comment (purpose, tables touched, anything risky); lowercase SQL; a comment before
  every `drop`, `truncate` or column change saying why it is safe.
- Changes made in the dashboard: capture them with `supabase db diff -f <name>`, read the generated SQL,
  and commit it. Production changes only through `supabase db push` or the deploy pipeline.
- `supabase db reset` replays every migration plus `seed.sql` locally: run it before pushing to prove the
  chain still applies from zero.
- The zero-downtime rules of `migrations-zero-downtime.md` apply unchanged: Supabase is Postgres, and the
  API keeps serving while the migration runs.

### A new table, complete

```sql
-- create todos: one row per task, owned by a user; read and written only by its owner
create table public.todos (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (length(title) <= 500),
  done boolean not null default false,
  created_at timestamptz not null default now()
);
create index todos_user_id_idx on public.todos (user_id);

alter table public.todos enable row level security;

-- one policy per operation and role, each with a `to` clause
create policy "todos: owner selects" on public.todos
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "todos: owner inserts" on public.todos
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "todos: owner updates" on public.todos
  for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "todos: owner deletes" on public.todos
  for delete to authenticated using ((select auth.uid()) = user_id);
```

What each part buys:

- **RLS in the same migration as the table.** Between two migrations the table is open to the anon key.
- **One policy per operation and role**, never `for all`: each reads alone, and adding `anon` read later
  does not widen writes. Separate policies for `anon` and `authenticated` even when the logic matches.
- **`to authenticated`**: requests from `anon` stop at the role check, before the expression runs.
  Without `to`, the policy applies to `public` (every role).
- **`(select auth.uid())`**: evaluated once per statement instead of once per row (an initPlan); on large
  tables this is the difference between milliseconds and seconds. Same for `auth.jwt()` and any
  function whose result does not depend on the row.
- **Index every column a policy filters on** (`user_id` here, `tenant_id` in multi-tenant tables): the
  policy is a `where` clause added to every query.
- **`update` with `using` and `with check`**: Postgres reuses `using` as the check when `with check` is
  missing, but writing both says which rows may be touched and what they may become.
- Never `or auth.uid() is null`: `auth.uid()` is null for every anon request, so that branch returns
  every row.
- Clients should still filter (`.eq('user_id', userId)`): the planner uses the index on the explicit
  filter; the policy alone protects but can scan.

### Multi-tenant and roles

- Tenant membership in a table (`memberships(user_id, org_id, role)`) and policies of the form
  `org_id in (select org_id from memberships where user_id = (select auth.uid()))`, with an index on
  `memberships (user_id, org_id)`.
- When the subquery itself is under RLS or gets heavy, move it to a `security definer` function in a
  non-exposed schema (`private`), with `set search_path = ''` and schema-qualified names, `stable`, and
  `revoke execute ... from anon`.
- Roles from `auth.jwt() -> 'app_metadata'` (set by the server) or the membership table, never
  `user_metadata` (the user can write it).

### Views, functions, triggers

- Views: `create view ... with (security_invoker = true)`, or they read as their owner and bypass RLS.
  Materialized views have no RLS: keep them out of exposed schemas.
- Every function: `set search_path = ''`. `security definer` only when it must bypass RLS, and then it
  checks `auth.uid()` itself.
- Triggers that write audit rows or counters run with the caller's rights unless their function is
  `security definer`; prefer `security invoker` functions with policies that allow the write.

### Server and client

- Server code (route handlers, server actions, Edge Functions) uses `createServerClient` from
  `@supabase/ssr` with the user's cookies: queries run as the user, RLS applies. Browser code uses
  `createBrowserClient`.
- The `service_role` key bypasses RLS: only in server-only modules for admin jobs (webhooks, cron), never
  in a client bundle. A webhook that writes with the service role must do its own authorization: the
  signature check is its proof of origin.
- Type queries with the generated types: `supabase gen types typescript --local > database.types.ts`
  after each migration, committed with it.

### Checks

- `scripts/check-rls.sh --db-url postgresql://postgres:postgres@127.0.0.1:54322/postgres` against the
  local stack after `supabase db reset`: no table without RLS, no `user_metadata` in a policy, no view
  without `security_invoker`, no `security definer` function without a fixed `search_path`.
- `supabase db lint` and the dashboard Security and Performance Advisors catch the same families
  (`rls_disabled_in_public`, `auth_rls_initplan`, `unindexed_foreign_keys`, `function_search_path_mutable`).
- Policy behaviour is proved by pgTAP tests as two users (the `testing` hub, section Testing above).

## Architecture

Read when designing the schema of a Supabase project, deciding what the auto-generated Data API exposes,
or choosing where logic runs (RLS, database functions, Edge Functions, the app server).

Versions: Supabase CLI 2.x, `@supabase/supabase-js` 2.x, Postgres 15 and 17, checked 2026-12-13. Sources:
Supabase "Securing your API" <https://supabase.com/docs/guides/api/securing-your-api> (re-read 2026-12-13),
"Using custom schemas", "Row Level Security", "Database functions", "Edge Functions"; research
`skills-veille-2026-12.md` §4.3 and §4.9.

### The schema is the API

- Every table, view and function in an exposed schema (`public` by default) is reachable through the Data
  API with the publishable key. Designing a table there is designing a public endpoint: grants decide
  whether a role reaches it, RLS decides which rows.
- Keep internal tables, helper functions and `security definer` functions in a **non-exposed schema**
  (`private`). Expose a deliberate surface: chosen tables in `public`, or a dedicated `api` schema of views
  and functions. Revoke default grants on `public` when new objects should stay closed until granted.
- Functions are executable by every role through `PUBLIC` by default: grant `execute` explicitly.
- An app that never calls the Data API from clients (everything through a server) can turn the Data API
  off; the decision is an ADR.

### Where logic runs

| Logic | Place | Why |
|---|---|---|
| Who may see or change which row | RLS policies | Applies to every client, the Data API included |
| Invariants on data | Constraints, triggers | Every writer passes through them |
| Multi-step transactional operation | A database function (`rpc`) | One transaction, one round trip |
| Third-party calls, secrets, webhooks | Edge Functions or the app server | Secrets never in the client |
| Rendering-time reads in Next.js | The DAL with `createServerClient` | Runs as the user, RLS applies |

### Tenancy and identity

- Shared tables with `tenant_id` (or `org_id`) plus RLS is the default model; tenant membership lives in a
  table or in `app_metadata` (server-set), never in `user_metadata` (user-editable).
- Profile data in `public.profiles` keyed by `auth.users.id` with `on delete cascade`; never expose
  `auth.users` directly.

### Contract

- Migrations in `supabase/migrations/` are the schema's source; no change made in the dashboard on a
  shared project.
- `supabase gen types typescript` output is part of the contract: regenerated and committed with each
  migration, and `supabase.from()` calls typed with it.
