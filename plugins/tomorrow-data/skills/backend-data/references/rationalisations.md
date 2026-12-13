# Rationalisations and red flags

Read when someone asks to skip a step "just this once": a direct `rename`, RLS turned off to unblock,
a webhook without dedupe, a migration edited in place, a cache "for now".

Sources: obra/superpowers rationalisation tables (method, read 2026-12); the references of this hub for
each fact; GitLab and strong_migrations on why drops and renames span releases.

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "The table is small, a plain `create index` is fine." | Tables grow, and the lock queue does not care about size: one long transaction ahead of the DDL freezes every query behind it. | `concurrently`, `lock_timeout`; it costs one line. |
| "Just rename the column, it's one line." | Old code still running reads the old name and errors for the whole deploy. | Expand/contract: add, dual-write, backfill, switch reads, drop later. |
| "We deploy everything at once, so drop it now." | Rolling deploys, workers and caches mean old code runs after the migration. | Stop using it in one release, drop it in the next. |
| "RLS blocks my query, disable it for now." | "For now" ships: the table becomes readable by anyone with the public key. RLS with no policy denying everything is the expected state. | Write the missing policy for that operation and role; keep RLS on. |
| "Use the service role key, it works." | It bypasses every policy; in a client it hands the database to every visitor. | User-scoped client on the server; service role only in server-only admin code. |
| "Duplicates are rare, skip the `event.id` table." | Providers deliver at least once by contract and retry for days; rare times volume is daily. | Unique key on the event id, in the same transaction as the effect. |
| "Parse the JSON first, verify after." | Re-serialised JSON no longer matches the signature, and parsing unverified input is acting on it. | Verify the raw body, then parse. |
| "Send the email right after the commit, it's fine." | The process can die between the commit and the send, or the send succeeds and the commit fails. | Outbox row in the same transaction; a worker sends. |
| "A random UUID per retry is an idempotency key." | Each retry then looks new: the double charge happens anyway. | One key per business operation, reused on every retry. |
| "Just fix the old migration file." | Databases that already applied it never re-run it; environments diverge silently. | A new migration that corrects the state. |
| "squawk isn't installed, so the migrations are fine." | A skipped check is unassessed, not clean. | Install it (`npm i -D squawk-cli`, `pip install squawk-cli`, or the binary) or say "unassessed" in the report. |
| "Add a cache, it'll be faster." | Without a measured slowness and an invalidation path, it trades a slow page for a wrong one. | Measure; fix the query or index first; cache with a TTL and a write-path invalidation. |
| "Store the price in a float, it's just display." | It reaches the charge. `19.99 * 100` is `1998.9999999999998`. | Integer minor units end to end. |

## Red flags in your own output

- A migration that changes a column's name, type or nullability in one step.
- A `create table` without `enable row level security` in a Supabase project.
- A webhook handler that does real work before returning 2xx, or never stores the event id.
- The words "should be safe", "rare", "for now", "temporarily" next to a data change.
