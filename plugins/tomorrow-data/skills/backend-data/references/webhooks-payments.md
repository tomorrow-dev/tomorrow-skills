# Webhooks and payments

Read when receiving webhooks from any provider (payments, auth, Git hosting, messaging), when building
checkout, subscriptions or refunds, or when code handles amounts of money. Stripe specifics, with a
complete handler, are in `references/stack-stripe.md`.

Sources (re-read 2026-12-13): Stripe "Receive Stripe events in your webhook endpoint"
<https://docs.stripe.com/webhooks>; Stripe "Idempotent requests"; stripe/ai `stripe-best-practices`
<https://github.com/stripe/ai>; Standard Webhooks specification <https://www.standardwebhooks.com/>
(signature scheme used by several providers, not re-read); microservices.io "Transactional outbox".

## 1. Receiving a webhook

A webhook is an unauthenticated `POST` from the internet that claims to come from a provider. Until its
signature is verified, it is attacker input.

1. **Verify the signature on the raw bytes** with the provider's SDK (`constructEvent`,
   `Webhook.verify`), before parsing JSON or acting. Frameworks that parse the body first
   (Express `json()`, Next.js pages API `bodyParser`) break verification: read the raw body
   (`await req.text()` in a route handler, `express.raw()` on that route).
2. **Reject stale timestamps** (the SDK default tolerance, 5 minutes for Stripe). Never set it to 0.
3. **Dedupe on the event id** in a table with a unique key, in the same transaction as the effects or the
   job that will carry them. Providers deliver at least once and retry for days.
4. **Answer 2xx fast**: record, enqueue, return. Slow handlers time out and get retried, which multiplies
   load during spikes (month-start renewals). Return 4xx only for a bad signature or a malformed request;
   a 5xx means "retry me".
5. **Do not depend on order.** Events arrive out of order and with second-level timestamps. Make state
   transitions monotonic (ignore an older status), or re-fetch the object from the provider's API.
6. **Re-fetch what decides money or access** (amount paid, subscription status) from the API instead of
   trusting the payload shape.
7. **Subscribe only to handled events**; answer 2xx to unknown types and ignore them.
8. Exempt the route from CSRF middleware; keep it out of cookie auth. Optional defence in depth: the
   provider's published IP ranges.
9. **Roll secrets** when exposed: providers accept two secrets during a rollover window (Stripe: up to 7
   days), so roll without downtime.

## 2. Fulfilment

- Fulfil from the verified webhook, never from the success redirect: the user controls the redirect, may
  close the tab before it loads, or forge it.
- Fulfilment is idempotent on the business object too (a unique `checkout_session_id` on `orders`): two
  distinct events for one change happen.
- Delayed payment methods (bank debits, vouchers) complete later: handle the "async succeeded" and
  "failed" events, and do not ship before payment is confirmed.
- Replays and missed events: providers let you resend (Stripe: dashboard up to 15 days, CLI up to 30), and
  a nightly reconciliation job compares recent provider objects with your records.

## 3. Money

- **Integer minor units** everywhere (`amount_cents bigint`, `1999`), with the currency next to it. Never
  floats: `0.1 + 0.2` is not `0.3`. Zero-decimal currencies (JPY) and three-decimal ones (KWD) exist:
  convert with the currency's exponent, not `* 100`.
- **Prices from the server**: Price IDs from env vars or the database, an allowlist of plans; never an
  amount, price or discount sent by the client.
- **Who pays for what comes from the session**: customer and subscription ids are looked up from the
  logged-in user, never read from the request.
- **Idempotency keys on every create** that moves money (charge, refund, transfer), derived from the
  business operation (`idempotency-outbox.md` §2).
- **Hosted pages first** (Checkout, Payment Element): card data never touches your servers, which keeps
  PCI scope minimal.
- Taxes, invoices and refunds through the provider's objects; your database stores ids and states, not
  card data.

## 4. Sending webhooks (when you are the provider)

- Sign each delivery (HMAC-SHA256 over `id.timestamp.body`, the Standard Webhooks scheme), include an
  event id and a timestamp, and document verification.
- Deliver from an outbox with retries and exponential backoff over hours to days, then disable the
  endpoint and notify.
- Send thin events (id and type) when payloads are sensitive or large; consumers fetch the object.
- Version the payloads; never change a field's meaning under the same version.

## 5. Red flags

- `JSON.parse(body)` or `req.json()` before signature verification.
- A handler that does the fulfilment, the email and the CRM update inline before answering.
- No unique key on `event.id` (or the business id it fulfils).
- `amount` read from the request body in a checkout endpoint.
- `price * 100` on a float, or `parseFloat` on a money field.
- Fulfilment in the success page's server component.
