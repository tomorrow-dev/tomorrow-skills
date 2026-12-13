# Idempotency, outbox and background jobs

Read when an endpoint creates something or moves money, when clients, queues or webhooks retry, when a
handler writes to the database and also calls another system (email, broker, payment, search index), or
when writing a job or a queue consumer.

Sources (re-read 2026-12-13): Stripe "Idempotent requests" <https://docs.stripe.com/api/idempotent_requests>;
brandur.org "Implementing Stripe-like idempotency keys in Postgres" (2017-10-27)
<https://brandur.org/idempotency-keys>; microservices.io "Pattern: Transactional outbox" (Chris
Richardson, page footer 2026) <https://microservices.io/patterns/data/transactional-outbox.html>;
Stripe "Receive Stripe events in your webhook endpoint" (duplicates, ordering). IETF draft
"The Idempotency-Key HTTP Header Field" (httpapi working group), for the header name only (not re-read).

## 1. Why

Networks fail after the server acted and before the client heard. The client retries; without
idempotency the order is created twice, the card charged twice, the email sent twice. Every write that
can be retried (by a client, a load balancer, a queue, a webhook sender, a cron re-run) must give the
same result the second time.

Three tools, from cheapest:

1. **Natural idempotency in the schema**: a unique key on the business identity (`orders.checkout_session_id`,
   `payments.invoice_id`), and `insert ... on conflict do nothing returning`. The second attempt finds
   the row. Prefer this whenever the operation has a natural key.
2. **Idempotency keys** for creates without a natural key, exposed to clients (section 2).
3. **The outbox** when one operation must change the database and tell another system (section 3).

## 2. Idempotency keys on your API

The client sends `Idempotency-Key: <uuid v4>` with each `POST` that creates or changes something; the
server remembers the first result for that key and replays it.

```sql
create table idempotency_keys (
  id bigint generated always as identity primary key,
  user_id uuid not null,
  key text not null check (length(key) <= 255),
  request_method text not null,
  request_path text not null,
  request_hash text not null,          -- hash of the normalised body
  locked_at timestamptz,               -- a request is working on it
  recovery_point text not null default 'started',
  response_code int,                   -- null until finished
  response_body jsonb,
  created_at timestamptz not null default now(),
  unique (user_id, key)                -- scoped per caller: two users may pick the same key
);
```

Flow:

1. Insert the key (`on conflict (user_id, key) do nothing`), or load the existing row, in its own
   transaction.
2. Existing row with a **different method, path or body hash**: answer **422** (or 409), "key reused with
   different parameters". Never execute.
3. Existing row **finished** (`response_code` set): replay the stored status and body, including a stored
   5xx when the operation's outcome was recorded as such.
4. Existing row **locked** by another request whose lock has not expired: **409**, "request in progress";
   the client retries later. Expired lock: take it over.
5. Run the operation in atomic phases: each phase is one transaction that does its local writes and
   advances `recovery_point` (`started` → `charge_created` → `finished`). A retry resumes from the last
   committed point instead of starting over.
6. Each call to a foreign system (payment, email) is its own phase, and carries its own idempotency key
   derived from the local key (`${key.id}-charge`), so the foreign side also dedupes.
7. Store the response, clear the lock.

Around it:

- Keys expire: a reaper deletes rows older than 24 to 72 hours. Before deleting unfinished ones, a
  completer pushes them to the end or lists them for a human.
- Validation errors (400) are not stored: the client fixes the body and may reuse the key.
- The client generates the key once per user intent (one per "Pay" click, kept across retries), not per
  HTTP attempt. Server-to-server: derive it from the business operation (`order-123-refund`).
- No personal data in keys.

Outgoing calls: when you call an API that supports keys (Stripe, many payment and messaging APIs), send a
key derived from your operation, the same on every retry. A random key per attempt removes the protection.

## 3. Transactional outbox

The problem: `commit; publish()` loses the message if the process dies between the two; `publish();
commit` sends a message about a row that may roll back. Two-phase commit is rarely available and slow.

The pattern: write the message to an `outbox` table **in the same transaction** as the business change. A
relay reads the outbox and publishes. The message exists if and only if the transaction committed.

```sql
create table outbox (
  id bigint generated always as identity primary key,
  aggregate_type text not null,
  aggregate_id text not null,
  event_type text not null,
  payload jsonb not null,
  created_at timestamptz not null default now(),
  published_at timestamptz
);
create index outbox_unpublished_idx on outbox (id) where published_at is null;

begin;
insert into orders (...) values (...) returning id;
insert into outbox (aggregate_type, aggregate_id, event_type, payload)
  values ('order', '42', 'order.created', '{"order_id": 42}');
commit;
```

Relay options:

- **Polling publisher**: a worker loops `select ... where published_at is null order by id limit 100 for
  update skip locked`, publishes, sets `published_at`. Simple; latency equals the polling interval.
- **Transaction log tailing**: Debezium or logical replication reads the WAL and publishes. Lower
  latency, more infrastructure.
- **No broker at all**: when the consumer is your own worker, the outbox table is the queue (section 5).

Properties to design for:

- **At least once.** The relay can publish then crash before marking the row. Every consumer must be
  idempotent.
- **Order** per aggregate follows the outbox order with one relay; with several relays or partitions,
  key messages by `aggregate_id` so one aggregate's events stay in order. Consumers still tolerate gaps.
- **Forgetting to write the outbox row** is the classic bug: put the write in the same repository or
  service method as the state change, not in the controller.
- Clean up published rows (delete after a few days, or partition by day).

## 4. Idempotent consumers

Every message, job or webhook handler assumes it will see the same message again.

```sql
create table processed_messages (
  consumer text not null,
  message_id text not null,
  processed_at timestamptz not null default now(),
  primary key (consumer, message_id)
);
-- in the same transaction as the handler's writes:
insert into processed_messages (consumer, message_id) values ('billing', $1) on conflict do nothing returning 1;
-- no row returned: already processed, commit and ack
```

- The dedupe insert and the effects commit together; marking "processed" in a separate transaction
  either loses or repeats work.
- When the effect is outside the database (an email), make the external call idempotent too (a key) or
  record the intent in the outbox and let one sender own it.
- Tolerate out-of-order delivery: compare versions or timestamps of the aggregate and ignore stale
  updates, or re-fetch the current state from the source.

## 5. Background jobs

- A job table works up to thousands of jobs per second: `for update skip locked`, a `run_at`, an
  `attempts` counter, a `last_error`. Libraries: pg-boss, graphile-worker, Oban, Solid Queue, River.
- Enqueue in the same transaction as the change that requires the job (it is an outbox).
- Retries with exponential backoff and jitter, a maximum, then a dead-letter state someone reads.
- Jobs are idempotent and resumable; a job that processes many rows works in batches and records
  progress.
- A timeout per job; a job that holds a transaction open while calling the network blocks vacuum and
  locks rows.
- Choosing a broker (SQS, RabbitMQ, Kafka, NATS) and its delivery semantics in depth is not covered yet
  (see coverage).

## 6. Red flags

- `await db.commit(); await queue.publish(...)` or `await sendEmail()` inside a request after the commit,
  with no outbox.
- A webhook or consumer with no dedupe store, "because duplicates are rare".
- A random idempotency key generated inside the retry loop.
- An `idempotency_keys` lookup that ignores the request body: a reused key with a new amount returns the
  old charge silently.
- Uniqueness of a business operation enforced by a `select` before the `insert`.
