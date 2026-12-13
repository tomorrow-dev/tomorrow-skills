---
name: backend-data
description: Change data and its plumbing without downtime or double effects - Postgres schemas, zero-downtime migrations (squawk), Row Level Security, webhooks and payments, idempotency keys, the transactional outbox, background jobs and caches. Use when writing or reviewing a migration (supabase/migrations/, migrations/, prisma/migrations/, *.sql, schema.prisma), a table, index, constraint or RLS policy, a webhook handler or a Stripe checkout or subscription, an endpoint that must not run twice, a queue consumer or job, or a cache, and on "migration", "ajoute une colonne", "renomme la colonne", "politique RLS", "webhook Stripe", "idempotence", "outbox", "double paiement". Not for a security review of a diff (security), writing pgTAP or webhook tests (testing), profiling a slow query in production (perf), choosing a database or writing an ADR (architecture), leaked keys (security), consent and retention (privacy), checkout UI (frontend-ui), or dependency upgrades (maintenance).
invocation: auto
stacks: [postgres, supabase, stripe]
---

# Backend data

Data outlives code: a bad deploy rolls back in a minute, a dropped column or a double charge does not.
And while a migration runs, the old code still serves traffic; while a webhook is handled, its sender is
already retrying. So every change here is built to run next to the previous version, and twice.

**No "done" without proof.** The checks ran in this session and their output says they pass.
**No secret committed.** Credentials live in the environment or a secret store.

## Steps

1. **Name the change and its blast radius**: which tables (with their row counts), which code reads them,
   which external systems are called. Done when you can say what the old code does with the new schema.
2. **Pick the safe form** from the rules below and the references. Done when each statement is either
   lock-light or split into expand and contract steps, each tied to a deploy.
3. **Write it** with the stack's conventions (`references/stack-*.md`). Done when the migration, the code
   and the policy or handler are in the same change, in the order they must ship.
4. **Run the oracles**: `scripts/lint-migrations.sh --base <base>` (squawk and file names; exit 3 means
   squawk is missing: unassessed, never clean), the migration chain from zero (`supabase db reset` or the
   ORM's reset), and `scripts/check-rls.sh` against that database when RLS is in play. Done when each
   exited 0 or every finding is fixed or silenced with a reason.
5. **Prove the behaviour** with tests (the `testing` hub): policies as owner, other user and anon; a
   webhook signed, badly signed and replayed; a create retried with the same key. Done when they ran in
   this session and pass.

## Rules

- **Expand, then contract.** Add, dual-write, backfill in batches, switch reads, then drop in a later
  release. A rename, a type change or a drop in one step breaks the code still running: during a deploy
  the old version serves traffic. Asked for "just the one-line rename" under time pressure, give the
  expand step that ships now (add the column, write both) and the later steps in a line each; a
  `rename column` on a live table is not a shortcut you hand over.
- **Every migration sets `lock_timeout`** (and `statement_timeout`); indexes `concurrently`; foreign keys and
  checks `not valid`, then `validate`; unique through `create unique index concurrently ... using index`;
  `not null` through a validated check. Types: `bigint` identity, `text`, `timestamptz`, `jsonb`.
- **An applied migration is history**: never edit it; write the next one.
- **RLS on every table in an exposed schema, in the migration that creates it**: one policy per
  operation and role with a `to` clause, `(select auth.uid())`, an index on every column a policy
  filters on, `security definer` functions with `search_path = ''`, views `security_invoker`. A query
  that returns nothing under RLS needs a policy, never RLS off.
- **The database enforces invariants**: `not null`, `unique`, foreign keys, `check`. A `select` before an
  `insert` is a race; `on conflict` is not.
- **Webhooks**: verify the signature on the raw body first, dedupe on the event id in the same
  transaction as the effect, answer 2xx fast and work in a job, tolerate any order, fulfil from the
  webhook and never from the success redirect.
- **Money**: integer minor units, prices from server-side ids (env vars or the database), never an amount
  from the client; an idempotency key derived from the business operation on every create that charges.
- **Idempotent writes**: a natural unique key first; otherwise an idempotency-keys table where the same
  key with a different body answers 422, a running one 409, a finished one replays its response.
- **Outbox**: the message row commits in the same transaction as the change; a relay publishes; delivery
  is at least once, so every consumer dedupes.
- **Cache only what you measured as slow**, with a TTL, a staleness budget, invalidation after the commit,
  and keys that include the tenant.

## When the change touches

| Area | Read |
|---|---|
| A migration: column, index, constraint, rename, type, drop, backfill | [zero-downtime migrations](references/migrations-zero-downtime.md) |
| Tables, keys, types, constraints, indexes, request-path queries, pooling | [Postgres design](references/postgres-design.md) |
| A policy, a table reachable through the API, "RLS returns nothing" | [RLS](references/rls.md) |
| A create that may be retried, a queue, a job, a DB write plus an external call | [idempotency and outbox](references/idempotency-outbox.md) |
| A webhook from any provider, checkout, subscriptions, refunds, amounts | [webhooks and payments](references/webhooks-payments.md) |
| A cache, stale data after a write, HTTP cache headers | [caching](references/caching.md) |
| Postgres versions, lock table, type defaults | `references/stack-postgres.md`, section Backend data |
| `supabase/` exists: migration names, policies, keys, clients | `references/stack-supabase.md`, section Backend data |
| Stripe: Checkout, webhook handler, idempotency keys | `references/stack-stripe.md`, section Backend data |
| Pressure to skip a step, "just rename it", "turn RLS off" | [rationalisations](references/rationalisations.md) |

## Scripts

- `scripts/lint-migrations.sh [--base <ref>] [files...]`: squawk on the migrations, Supabase names and
  timestamps, edits to migrations that exist at the base. Exit 1 on a finding, 3 when squawk is missing.
- `scripts/check-rls.sh [--db-url <url>] [--schemas a,b]`: runs `scripts/check-rls.sql` with psql; tables
  without RLS, risky policies, views and definer functions. Exit 1 on an error row, 3 when unassessed.

Done when every line of [checklist.md](checklist.md) holds. Coverage of the research:
[coverage](references/coverage.md).
