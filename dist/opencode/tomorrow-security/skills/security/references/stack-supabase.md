# Supabase

The shared Supabase reference (ADR 0038): each hub that declares `stacks: [supabase]` gets this whole
file; read the section of the hub you are in.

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
