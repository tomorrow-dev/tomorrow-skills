# Zero-downtime migrations

Read before writing or reviewing any migration on a table that serves traffic: a new column, a
constraint, an index, a rename, a type change, a drop, a backfill.

Sources (read 2026-12-13): ankane/strong_migrations README <https://github.com/ankane/strong_migrations>
(dangerous operations and their safe forms, timeouts, lock retries); GitLab "Avoiding downtime in
migrations" <https://docs.gitlab.com/development/database/avoiding_downtime_in_migrations/> (drops and
renames over several releases, post-deployment migrations, batched background migrations,
`with_lock_retries`); squawk rules and CLI <https://squawkhq.com/docs/rules>,
<https://squawkhq.com/docs/cli>; Postgres 13 to 18 docs on `ALTER TABLE` and locking. Version details:
`references/stack-postgres.md`.

## 1. The model: old code and new schema run together

During a deploy, the previous version of the application keeps serving while the migration runs, and
for a while after (rolling deploys, long-lived workers, mobile clients that never update). So every
migration must be compatible with the code before it and the code after it. Two consequences:

- **Expand, then contract.** First add what the new code needs (expand), ship code that uses it, and only
  when no running code reads the old shape, remove it (contract). A breaking change is always at least
  two deploys.
- **Locks are the outage, not the duration.** A statement that needs an `access exclusive` lock waits
  behind any running transaction, and every query that arrives after it waits behind it. Set
  `lock_timeout` so the migration fails fast and retries instead of freezing the table.

## 2. Every migration session

```sql
set lock_timeout = '5s';
set statement_timeout = '15min';
```

- Retry on lock timeout with backoff (3 to 5 attempts), outside peak hours if it keeps failing. ORMs:
  strong_migrations `lock_timeout_retries`, GitLab `with_lock_retries`; plain SQL runners: retry the file.
- One risky statement per migration file, so a failure leaves a known state. Statements that cannot run
  in a transaction (`create index concurrently`, `alter type ... add value` before 12) get their own
  file and the runner's no-transaction mode (`disable_ddl_transaction!`, Prisma: a separate migration,
  golang-migrate: one statement per file).
- Know the table: `reltuples` and size before touching it (stack-postgres). What is instant on 10k rows
  holds a lock for minutes on 100M.

## 3. Recipes

### Add a column

- Nullable, or with a constant default (Postgres 11+): metadata only, safe.
- With a volatile default (`now()` is stable and fine; `random()`, `gen_random_uuid()`,
  `clock_timestamp()` rewrite): add it without the default, set the default, backfill in batches.
- `not null` on a new column with a constant default is safe on 11+. `not null` without a default on a
  non-empty table fails; on an empty one it is fine.

### Make an existing column NOT NULL

```sql
-- migration 1 (after the code writes the column on every insert, and the backfill is done)
alter table orders add constraint orders_tenant_id_not_null check (tenant_id is not null) not valid;
-- migration 2: scans without blocking writes
alter table orders validate constraint orders_tenant_id_not_null;
-- migration 3: instant on 12+, the validated check proves it
alter table orders alter column tenant_id set not null;
alter table orders drop constraint orders_tenant_id_not_null;
```

On Postgres 18, `alter table orders add constraint orders_tenant_id_nn not null tenant_id not valid;` then
`validate constraint` does the same in two steps.

### Add a foreign key or a check

```sql
alter table orders add constraint orders_customer_fk
  foreign key (customer_id) references customers (id) not valid;   -- instant, new rows checked
alter table orders validate constraint orders_customer_fk;          -- separate migration, no write lock
```

Index the referencing column (`customer_id`) too: deletes on the parent scan it otherwise.

### Add a unique constraint

```sql
create unique index concurrently orders_external_id_key on orders (external_id);
alter table orders add constraint orders_external_id_key unique using index orders_external_id_key;
```

A failed concurrent build leaves an `invalid` index: `drop index concurrently` it and retry.

### Add or drop an index

`create index concurrently` and `drop index concurrently`, each alone, outside a transaction. Composite
indexes: the most selective equality columns first, three columns at most unless a measured query needs
more. Partial indexes for fixed predicates (`where deleted_at is null`).

### Rename a column or a table

Never `rename column` while code reads the old name. Expand and contract:

1. Add the new column; write both (application dual-write or a trigger); deploy.
2. Backfill the new column in batches; deploy code that reads the new column.
3. Stop writing the old column; deploy.
4. Drop the old column (section "Drop") in a later release.

For a table: create the new table or a view under the new name, dual-write, backfill, move reads, drop.
On small tables a view (`create view new_name as select ... from old_name`) bridges one release.

### Change a column type

Binary-compatible changes are safe (`varchar(n)` to `text`, widening `varchar(n)`, `numeric(p, s)` to a
larger precision). Anything else rewrites the table under an exclusive lock: use the rename recipe with a
new column of the new type, and cast during the backfill. `int` to `bigint` on a primary key is the
classic case; start with `bigint` to avoid it.

### Drop a column or a table

1. Stop reading and writing it in code; ORMs that list columns (`select *`, ActiveRecord, Prisma) must
   ignore it first (`ignored_columns`, remove it from `schema.prisma`). Deploy.
2. Drop it in the next release, with `lock_timeout`. Keep a backup or a rename-first step when the data
   might be needed.

Never in the same deploy as the code change that stops using it: the old code still running would fail.

### Backfill

```sql
-- repeat until 0 rows: small batches, each its own transaction, keyed on the primary key
update orders set tenant_id = c.tenant_id
from customers c
where orders.customer_id = c.id
  and orders.id in (select id from orders where tenant_id is null order by id limit 5000);
```

- Outside the schema migration (a job or a script), resumable, idempotent, throttled (sleep between
  batches, watch replication lag).
- Never one `update` over the whole table: one long transaction, a lock held on every row, bloat, and
  replicas falling behind.
- Code writes the new column for new rows before the backfill starts, or the backfill never finishes.

### Enums and types

`alter type ... add value` is safe but cannot be used in the same transaction (before 12, cannot run in
one at all). Removing a value needs a new type: prefer a `check` constraint or a lookup table.

## 4. squawk

`scripts/lint-migrations.sh [--base <ref>] [files...]` runs squawk on the migration files (changed since
`<base>`, or all of them) and checks Supabase file names. Exit 3 when squawk is missing: the lint is
unassessed, not clean. Rules that fire most and what they mean:

| Rule | Fix |
|---|---|
| `require-concurrent-index-creation`, `require-concurrent-index-deletion` | `concurrently`, alone in its file |
| `ban-concurrent-index-creation-in-transaction` | Run that file without a transaction |
| `constraint-missing-not-valid` | `not valid`, then `validate constraint` later |
| `adding-foreign-key-constraint` | Same, `not valid` first |
| `disallowed-unique-constraint` | Unique index concurrently, then `using index` |
| `adding-not-nullable-field`, `adding-required-field` | Check constraint recipe, or a default |
| `changing-column-type` | Expand/contract |
| `renaming-column`, `renaming-table` | Expand/contract |
| `ban-drop-column`, `ban-drop-table` | Two releases; ignore in code first |
| `require-timeout-settings` (`lock_timeout`, `statement_timeout`) | The two `set` lines of section 2 |
| `prefer-bigint-over-int`, `prefer-identity`, `prefer-text-field`, `prefer-timestamptz` | The types of stack-postgres |
| `prefer-robust-stmts` | `if not exists` / `if exists`, so a retried migration does not fail half-way |

Silence a rule only with a reason: `-- squawk-ignore ban-drop-column` on the statement, after the code
stopped using the column, with the release that stopped it in the comment. Team-wide exclusions and
`pg_version` go in `.squawk.toml` at the repository root.

## 5. Process

- The migration and the code that needs it ship in the order of section 1; the PR says which deploy each
  step belongs to.
- A migration is tested from zero (`supabase db reset`, `prisma migrate reset`, a fresh container) and
  against a copy with production volume when it touches a large table.
- Down migrations: write them when the tool runs them, but plan to roll forward. A dropped column has no
  down.
- Applied migrations are history: never edit one that reached a shared database; write the next one.

## 6. Red flags

- `alter table ... rename` in the same PR as the code that uses the new name.
- `add column ... not null` without a default on a table that has rows.
- `create index` without `concurrently` on a table bigger than a few thousand rows.
- A single `update` without `where id in (... limit n)` over a large table.
- A migration with no `lock_timeout` on a busy table.
- `drop column` in the same release that stops reading it.
- An edited migration file that already exists on the main branch.
