# Done: backend-data

- [ ] Migrations lint clean: `scripts/lint-migrations.sh --base <base>` exited 0, or each squawk finding is fixed or carries a `-- squawk-ignore <rule>` with its reason; exit 3 is reported as unassessed.
- [ ] No applied migration was edited: `git diff --name-status --diff-filter=M <base> -- supabase/migrations migrations db/migrations prisma/migrations` is empty (the lint above fails on it too).
- [ ] The chain applies from zero: `supabase db reset` (or `prisma migrate reset --force`, or the runner on a fresh database) exited 0 in this session.
- [ ] Every statement on a live table is lock-light: `grep -niE 'create (unique )?index' <migrations>` hits all say `concurrently`; `grep -niE 'add constraint' <migrations>` hits on existing tables say `not valid` or `using index`; `grep -il 'lock_timeout' <migrations>` lists each file that alters an existing table.
- [ ] Renames, type changes and drops are split into expand and contract steps across deploys: `grep -niE 'rename (column|to)|alter column .* type|drop (column|table)' <migrations>` hits are each justified in the PR (manual).
- [ ] No table without RLS in an exposed schema, no risky policy: `scripts/check-rls.sh` exited 0 against the reset database; exit 3 is reported as unassessed.
- [ ] Each new table in a Supabase migration enables RLS in the same file: `grep -c 'create table' <file>` is at most `grep -c 'enable row level security' <file>`.
- [ ] Policies are tested as owner, another user and anon: `supabase test db` exited 0 and the table appears in `supabase/tests/` (the `testing` hub).
- [ ] Webhooks verify the raw body and dedupe: `grep -rnE 'constructEvent|verify' <handler>` and `grep -rnE 'event\.id|on conflict' <handler>`; a replay test passes (manual reading of the handler).
- [ ] Money is integer and server-priced: `git diff <base> | grep -nE '^\+.*(parseFloat|toFixed|\* ?100\b|amount: *(req|body|input))'` has no hit on a money path (manual triage).
- [ ] Every create that charges or refunds sends an idempotency key derived from the operation: `grep -rnE 'idempotencyKey|Idempotency-Key' <changed files>` near each create (manual).
- [ ] A database write followed by a publish, email or external call goes through an outbox or a job enqueued in the same transaction: manual reading of the diff.
- [ ] A new cache states its TTL, staleness budget, invalidation and key (tenant included): manual.
