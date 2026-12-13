# Data design

Read when choosing a datastore, designing tables or documents, a tenancy model, identifiers, or a schema
that other code will depend on. Migration mechanics (zero-downtime, squawk, backfills) and RLS policies
themselves belong to `backend-data`; this reference is the shape and the decision.

Sources: PostgreSQL 17 documentation, "Data Definition" and "Constraints" (read 2026-12); the PostgreSQL
wiki "Don't Do This" <https://wiki.postgresql.org/wiki/Don't_Do_This> (read 2026-12); Martin Kleppmann,
*Designing Data-Intensive Applications* (2017), chapters 2-3 and 5-7; RFC 9562 (UUID version 7, 2024-05);
Supabase "Securing your API" <https://supabase.com/docs/guides/api/securing-your-api> (read 2026-12-13);
research `skills-veille-2026-12.md` §4.3 and §4.9.

## 1. Choosing a datastore

Default: **PostgreSQL**. It covers relational data, JSON documents (`jsonb`), full-text search, queues
(`SKIP LOCKED`), vectors (pgvector) and geodata well enough until a measured need says otherwise. A second
datastore is an ADR with the need measured:

| Need | Candidate | Cost of adding it |
|---|---|---|
| Cache, rate-limit counters, short-lived locks | Redis / Valkey | Another thing to run; data loss on restart unless configured |
| Search with relevance tuning, facets, typos at scale | OpenSearch, Meilisearch, Typesense | Sync pipeline, eventual consistency |
| Analytics over billions of rows | ClickHouse, BigQuery, DuckDB | ETL, a second schema |
| Blobs | Object storage (S3-compatible) | Signed URLs, lifecycle rules |
| Event log, fan-out | Kafka, NATS, a Postgres outbox first | Ordering, retention, consumer offsets |

## 2. Modelling

- **Model the domain's invariants in the schema**, not only in code: `not null`, `check`, `unique`,
  foreign keys, exclusion constraints. The database is the last line every writer passes through,
  scripts and admin consoles included.
- **Normalise first** (third normal form), denormalise for a measured read path, and document who keeps
  the copy in sync (a trigger, a job, the write path).
- **`jsonb` for data that is truly schemaless or owned by someone else** (a webhook payload, user-defined
  fields), not to avoid designing a table. Anything you filter, join or constrain on becomes a column.
- **Types**: `bigint` or `uuid` keys, never `int` (it runs out); `text` with a `check` on length rather
  than `varchar(n)`; `timestamptz`, never `timestamp`; `numeric` or integer minor units for money, never
  `float`; enums as a lookup table or a `check` when values will change, Postgres `enum` only when they
  will not.
- **Identifiers**: UUIDv7 (RFC 9562, time-ordered, index-friendly) or `bigint generated always as identity`
  inside, an opaque or prefixed id outside (see [api-design](api-design.md)).
- **Time**: `created_at` and `updated_at` (`timestamptz default now()`) on every mutable table; store UTC.
- **Deletion**: hard delete by default. Soft delete (`deleted_at`) only with a reason (undo, audit,
  legal hold) and with every query, unique index and policy filtering it (partial indexes `where deleted_at
  is null`). Retention and erasure rules come from `privacy`.
- **History**: when "what was it on that date?" matters (prices, contracts, permissions), an append-only
  history table or temporal columns, decided upfront.

## 3. Ownership and boundaries

- **One owner per table**: one module (or service) writes it; others read through its interface or a view.
  Two writers to a table share a hidden decision ([modules](modules.md)).
- **Exposed versus private**: with an auto-generated API (Supabase Data API, PostgREST, Hasura), every
  table in an exposed schema is an API. Keep internal tables and helper functions in a non-exposed schema
  (`private`), expose a deliberate surface (a dedicated `api` schema or chosen tables in `public`), and
  revoke default grants where new objects should stay unreachable.
- **Services do not share a database**. If two services need the same data, one owns it and publishes
  changes (an outbox, `backend-data`).

## 4. Multi-tenancy

| Model | When | Cost |
|---|---|---|
| Shared tables with a `tenant_id` column (+ RLS) | Default for SaaS | Every query and index includes `tenant_id`; isolation rests on policies, tested |
| Schema per tenant | Few large tenants, per-tenant customisation | Migrations multiplied, connection pooling harder |
| Database per tenant | Regulatory isolation, very large tenants | Operations multiplied |

The choice is an ADR. Shared tables: `tenant_id not null` on every tenant-owned table, composite indexes
starting with it, foreign keys that include it where the engine allows, and RLS or a query layer that
cannot forget it.

## 5. Evolution

- Schema changes ship as **expand then contract**: add the new shape, write both, backfill, read the new,
  stop writing the old, drop it in a later deploy. A rename is never one step. Mechanics and lock rules:
  `backend-data`.
- The schema is code: migrations in the repository, reviewed, never edited after they ran on a shared
  environment.
- Generated types (`supabase gen types`, Prisma, `sqlx` offline data) are part of the contract and are
  regenerated in the same pull request.

## 6. Review checklist

- [ ] Every invariant the domain states has a constraint (or a reason it cannot).
- [ ] Keys are `bigint`/identity or UUIDv7; times are `timestamptz`; money is not a float.
- [ ] Each new table has one owning module and, if exposed, RLS (`backend-data` checks the policies).
- [ ] Tenant-owned tables carry `tenant_id` and their indexes start with it.
- [ ] Soft delete, history and retention are decided, not defaulted.
- [ ] A new datastore or tenancy model has an ADR.
