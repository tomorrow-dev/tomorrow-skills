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
  (`select`, `insert` with `with check`, `update`, `delete`). An `update` policy without `with check`
  lets a user move a row to someone else.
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
  `update` needs both `using` (which rows) and `with check` (what they may become), or a user moves a
  row to another owner.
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
