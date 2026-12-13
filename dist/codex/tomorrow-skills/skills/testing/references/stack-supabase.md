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
