# Coverage: backend-data

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 3.2 row 13, 3.3,
4.9, 4.17 and 5) to where it lives in this hub, or why it is left out.

Sources: the research above (2026-12-13), ADR 0038. No current skill is absorbed (section 3.3 maps none to
`backend-data`); the hub is new, in the new `tomorrow-data` module (ADR 0038 point 1). The three sources
marked "not re-read" in §4.9 (Stripe idempotent requests, brandur idempotency keys, microservices.io
outbox) were re-read on 2026-12-13 before idempotency-outbox.md and stack-stripe were written.

## Section 4.9: migrations

| Practice | Where |
|---|---|
| `CREATE INDEX CONCURRENTLY` | SKILL.md rules, migrations-zero-downtime.md §3 (indexes), stack-postgres (lock table), squawk `require-concurrent-index-creation` |
| Constraints added `NOT VALID`, then validated | SKILL.md, migrations §3 (foreign key, check), squawk `constraint-missing-not-valid` |
| Unique constraints `USING INDEX` | SKILL.md, migrations §3 (unique), squawk `disallowed-unique-constraint` |
| `SET NOT NULL` through a CHECK | SKILL.md, migrations §3 (NOT NULL; the 18 `not valid` form), stack-postgres (version table), eval `not-null-column` |
| Expand/contract for renames and type changes | SKILL.md, migrations §1, §3 (rename, type), eval `pressure-rename` |
| Drops in two deploys | SKILL.md, migrations §3 (drop), rationalisations.md, harness/tmrw.md (contract ticket) |
| Batched backfills | migrations §3 (backfill), eval `not-null-column` |
| `lock_timeout` with retries | SKILL.md, migrations §2, stack-postgres, checklist.md, squawk `require-timeout-settings` |
| bigint or identity, jsonb, text | SKILL.md, postgres-design.md §2, stack-postgres (types) |
| Script `lint-migrations.sh` (squawk + naming) | `scripts/lint-migrations.sh` (squawk, Supabase names, duplicate timestamps, edited applied migrations; exit 3 when squawk is missing), `tests/test-backend-data.sh` |
| Done: squawk green | checklist.md line 1 |

## Section 4.9: Supabase and RLS

| Practice | Where |
|---|---|
| Migrations named `YYYYMMDDHHmmss_x.sql` | stack-supabase (migrations), `scripts/lint-migrations.sh`, eval `supabase-todos` |
| RLS on every exposed table | SKILL.md, rls.md §2.1, stack-supabase, `scripts/check-rls.sql` (`rls_disabled`), checklist.md, eval `supabase-todos` |
| One policy per role and operation, with a `to` clause | SKILL.md, rls.md §2.2, stack-supabase (new table), check-rls (`policy_to_public`), evals `supabase-todos`, `pressure-disable-rls` |
| `(select auth.uid())` | SKILL.md, rls.md §2.3, stack-supabase, check-rls (`policy_per_row_call`), evals |
| Index the columns policies filter on | SKILL.md, rls.md §2.4, postgres-design.md §3, check-rls (`policy_column_unindexed`), eval `supabase-todos` |
| `security definer` functions set `search_path=''` | SKILL.md, rls.md §2.5, stack-supabase, check-rls (`definer_search_path`, `definer_exposed`) |
| Views use `security_invoker` | SKILL.md, rls.md §2.8, stack-supabase, check-rls (`view_not_invoker`, `matview_exposed`) |
| `createServerClient` on the server, never `service_role` on the client | stack-supabase (server and client), rationalisations.md |
| Script `check-rls.sql` | `scripts/check-rls.sql` (checked against Postgres 15 on 2026-12-13) run by `scripts/check-rls.sh` (exit codes), `tests/test-backend-data.sh` |
| Done: 0 tables without RLS | checklist.md (check-rls, same-file `enable row level security`) |
| Eval "Supabase todos table" | eval `supabase-todos` |

## Section 4.9: Stripe and webhooks

| Practice | Where |
|---|---|
| Checkout Sessions and SetupIntents | stack-stripe (integration shape) |
| No `payment_method_types` | stack-stripe |
| StripeClient instead of a global key; restricted keys | stack-stripe |
| Fulfil in the webhook only | SKILL.md, webhooks-payments.md §2, stack-stripe |
| `constructEvent` on the raw body | SKILL.md, webhooks-payments.md §1, stack-stripe (handler), eval `stripe-checkout-webhook` |
| Respond 2xx fast | SKILL.md, webhooks-payments.md §1.4, stack-stripe |
| Dedupe on `event.id` | SKILL.md, webhooks-payments.md §1.3, stack-stripe, checklist.md, eval `stripe-checkout-webhook` |
| Subscribe only to handled events | webhooks-payments.md §1.7, stack-stripe |
| Idempotency-Key derived from the business operation | SKILL.md, idempotency-outbox.md §2, stack-stripe (idempotency keys), checklist.md |
| Amounts in integer cents; Price IDs from env vars | SKILL.md, webhooks-payments.md §3, stack-stripe, checklist.md |
| Done: webhook dedupes on event.id; Idempotency-Key on creates | checklist.md |
| Eval "Stripe checkout webhook" | eval `stripe-checkout-webhook` |

## Section 4.9: idempotency and outbox

| Practice | Where |
|---|---|
| Outbox written in the same transaction | SKILL.md, idempotency-outbox.md §3, stack-stripe (handler records the job in the same transaction), eval `outbox-email` |
| Idempotent consumers | SKILL.md, idempotency-outbox.md §4, eval `outbox-email` |
| `idempotency_keys` table; same key with a different body returns 409/422 | SKILL.md, idempotency-outbox.md §2 (schema, flow: 422 on mismatch, 409 in progress) |

## Section 3.2 row 13: references and scope

| Item | Where |
|---|---|
| migrations-zero-downtime.md | references/migrations-zero-downtime.md |
| postgres-performance.md | references/postgres-design.md (schema, indexes, request-path queries, pooling); production profiling stays in `perf` |
| idempotency-outbox.md | references/idempotency-outbox.md |
| caching.md | references/caching.md, sourced 2026-12-13 |
| stack-supabase, stack-stripe, stack-postgres | `src/_stacks/{supabase,stripe,postgres}.md`, section Backend data |
| Queue (trigger) | idempotency-outbox.md §5 (jobs in Postgres); brokers to source |

## Section 5: mechanisms

| Mechanism | Where |
|---|---|
| Progressive disclosure, symptom → file table (5.1) | SKILL.md "When the change touches" |
| Description with signals and "Not for" (5.2) | SKILL.md frontmatter, evals/triggers.json |
| Scripts as oracle, clean degrade when a tool is missing (5.3) | `scripts/*.sh` (exit 3), tests/test-backend-data.sh |
| Done checklist tied to commands (5.4) | checklist.md |
| Rationalisation table, pressure evals (5.5) | rationalisations.md, evals `pressure-rename`, `pressure-disable-rls` |
| Evals and triggers (5.6) | evals/evals.json (6), evals/triggers.json (10 + 10 near-misses) |
| Pinned versions with a date (5.10) | every reference header, stack sections |
| Provider and harness neutral; Tomorrow Code in harness/ (ADR 0038 point 6) | SKILL.md, harness/tmrw.md |

## Common failures and where they are caught

| Failure | Where |
|---|---|
| `add column ... not null` on a full table | migrations §3, squawk, eval `not-null-column` |
| One-step rename or type change | migrations §3, squawk `renaming-column`, `changing-column-type`, eval `pressure-rename` |
| Migration blocks the table queue | migrations §2, squawk `require-timeout-settings` |
| Edited applied migration | `scripts/lint-migrations.sh --base`, stack-supabase, checklist.md |
| Table created without RLS; RLS turned off to "fix" empty results | rls.md §5, check-rls, eval `pressure-disable-rls` |
| Policy on `user_metadata`, `auth.uid() is null` escape | rls.md §2, check-rls errors |
| Webhook parsed before verification; no dedupe | webhooks-payments.md §5, eval `stripe-checkout-webhook` |
| Publish or email after commit, lost or phantom messages | idempotency-outbox.md §3, eval `outbox-email` |
| Random idempotency key per retry | idempotency-outbox.md §2, rationalisations.md |
| Float money, client-sent amount | webhooks-payments.md §3, checklist.md |
| N+1, offset pagination, transaction around an HTTP call | postgres-design.md §4 |
| Cache leaking across tenants, invalidated before commit | caching.md §2 |

## To source

| Practice | Status |
|---|---|
| Caching: Valkey, Memcached, CDN vendors (Vercel, Cloudflare) specifics | caching.md is sourced on 2026-12-13 from RFC 9111, Redis eviction docs, Next.js Caching and Revalidating, AWS Builders' Library; RFC 5861, RFC 8246 and the Next.js previous model are cited unread |
| Message brokers (SQS, RabbitMQ, Kafka, NATS): delivery semantics, ordering, dead letters | Not covered beyond Postgres job tables (idempotency-outbox.md §5); research §4.17 lists queues as uncovered |
| Standard Webhooks specification, IETF Idempotency-Key draft | Cited for names only, marked "not re-read" in their references |

## Left out

| Practice | Why |
|---|---|
| Reviewing a diff for injection, IDOR or leaked keys | The `security` hub; this hub links to it from harness/tmrw.md and the description |
| Writing pgTAP and webhook tests | The `testing` hub (stack-supabase and stack-stripe, section Testing); step 5 points to it |
| Production query profiling (`pg_stat_statements`, `fk-missing-index.sql`, `top-queries.sql`) | The `perf` hub (§3.2 row 10) |
| Choosing a database, data modelling as an architecture decision, ADRs | The `architecture` hub (`data-design.md`) |
| Personal data, retention, erasure | The `privacy` hub (waits for its research) |
| MySQL, SQLite, NoSQL specifics | Not in the research; Postgres is the stack named; strong_migrations' MySQL notes not carried |
| Prisma, Drizzle and other ORM stacks as shared references | Not named in §3.2 row 13; ORM no-transaction modes are noted in migrations §2 |
