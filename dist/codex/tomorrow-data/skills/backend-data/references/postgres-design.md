# Postgres schema and query design

Read when designing tables, keys, constraints and indexes, choosing types, writing a query that will run
on every request, or deciding where data integrity is enforced.

Sources (read 2026-12-13): Postgres docs "Data Types", "Constraints", "Indexes" (multicolumn, partial,
covering, `concurrently`), "Using EXPLAIN" <https://www.postgresql.org/docs/current/>; ankane
strong_migrations (types and index advice); squawk `prefer-*` rules; Supabase "RLS performance"
(indexes on policy columns). Versions in `references/stack-postgres.md`. Measuring and tuning slow
queries in production (`pg_stat_statements`, flame graphs) is the `perf` hub's.

## 1. The database enforces the invariants

Application checks race; constraints do not. Every rule that must hold for all rows lives in the schema:

- `not null` on every column that is always set; nullable means "unknown is a valid state".
- `unique` for natural keys (email per tenant, external ids, `checkout_session_id` on orders): the
  constraint is also the deduplication of retries and webhooks.
- `foreign key` with an explicit `on delete` (`cascade` for owned children, `restrict` for references
  that must not dangle, `set null` rarely).
- `check` for ranges and formats (`amount_cents >= 0`, `length(title) <= 500`, status values).
- Exclusion constraints for "no two overlapping bookings" (`exclude using gist`).

A validation in code that duplicates a constraint is fine for the error message; the constraint is the
guarantee. Map the constraint error (`23505` unique, `23503` foreign key, `23514` check) to a 409 or 422.

## 2. Keys and types

- Primary keys: `bigint generated always as identity`, or UUIDs when ids are exposed, merged across
  systems or created offline; prefer v7 (`uuidv7()` on 18, generated in the app before) for index
  locality. Never `serial` or `int` for a table that grows.
- Do not expose sequential ids where enumeration leaks business data (order counts); expose a UUID or a
  public slug next to the internal key.
- `text`, `timestamptz`, `jsonb`, `bigint` minor units for money, `numeric` for exact decimals; no
  `float` for money, no `timestamp` without time zone, no `json`, no `char(n)`.
- `jsonb` for genuinely variable attributes; a field you filter, join, constrain or index on deserves a
  column.
- Soft delete (`deleted_at`) only with a reason (undo, audit); then partial unique indexes
  (`where deleted_at is null`) and policies that hide deleted rows. Otherwise delete, and keep an audit
  table if history matters.
- `created_at timestamptz not null default now()` on every table; `updated_at` maintained by a trigger
  if you need it.

## 3. Indexes

- Every foreign key column gets an index (joins, and deletes on the parent).
- Every column an RLS policy or a tenant filter uses gets an index, leading the btree.
- Multicolumn: equality columns first, then the range or sort column (`(tenant_id, created_at desc)`
  serves "latest orders of a tenant").
- Partial indexes for hot subsets (`where status = 'pending'`), covering indexes (`include (...)`) for
  index-only scans of hot reads.
- Each index costs writes and memory: drop unused ones (`pg_stat_user_indexes.idx_scan = 0` over a full
  business cycle).
- Created `concurrently` on live tables (migrations reference).

## 4. Queries the application runs

- Parameterised always (`$1`, the ORM's bindings); never string-built SQL.
- No N+1: load a list and its children in one query (`join`, `in (...)`, the ORM's `include` or
  `with`), and check the query count of a list endpoint in a test or the query log.
- Keyset pagination for large or infinite lists (`where (created_at, id) < ($1, $2) order by created_at
  desc, id desc limit 50`); `offset` reads and throws away every skipped row.
- Select the columns you use; `select *` couples code to the schema and breaks column drops.
- Upserts: `insert ... on conflict (key) do update` (or `do nothing returning`) instead of
  select-then-insert, which races.
- Short transactions: no network call (HTTP, email, Stripe) while a transaction holds row locks. Do the
  call before, or after through the outbox.
- `select ... for update skip locked` for work queues in a table; `for update` alone serialises workers.
- Read `explain (analyze, buffers)` before shipping a query on a large table: a `Seq Scan` on a big table
  inside a request path, or estimated rows far from actual rows, needs an index or fresh statistics.

## 5. Connections

- Serverless and edge runtimes open a connection per instance: go through a pooler (PgBouncer, Supavisor,
  the provider's pooled URL) in transaction mode, and keep the direct URL for migrations.
- Transaction-mode pooling breaks session state: no `set` without `set local`, no session advisory locks,
  prepared statements only if the pooler supports them (Prisma `pgbouncer=true`, recent Supavisor and
  PgBouncer 1.21+ do).
- Set `statement_timeout` for the application role (seconds), longer for the migration role.

## 6. Red flags

- A table without a primary key, or a foreign key without an index.
- Uniqueness checked with a `select` before the `insert`.
- Money in `float`, times in `timestamp`, ids in `int`.
- A request that runs one query per row of a list.
- A transaction that waits on an HTTP call.
- `offset 10000` on a request path.
