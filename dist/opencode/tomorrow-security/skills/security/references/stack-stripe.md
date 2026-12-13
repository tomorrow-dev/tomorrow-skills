# Stripe

The shared Stripe reference (ADR 0038): each hub that declares `stacks: [stripe]` gets this whole file;
read the section of the hub you are in.

## Security

Versions: `stripe` Node SDK 19.x and later, Stripe API versions of 2025 and 2026 (pin yours), checked
2026-12-13. Sources: Stripe docs "Webhooks: verify signatures", "API keys" (restricted keys), "Idempotent
requests", "Checkout"; stripe/ai `stripe-best-practices` <https://github.com/stripe/ai>; research
`skills-veille-2026-12.md` §3.2.

### Keys

- Secret keys (`sk_live_`, `sk_test_`) and webhook secrets (`whsec_`) live in the server environment only.
  Prefer restricted keys (`rk_`) scoped to the calls the service makes.
- The publishable key (`pk_`) is public by design.
- A secret key in a commit, a log or a bundle: roll it in the dashboard first (old key expires), then
  remove it. Deleting the line does not stop someone who copied it.
- Pin the API version on the client (`new Stripe(key, { apiVersion })`) so a dashboard upgrade does not
  change payloads under you.

### Webhooks

- Verify every event with `stripe.webhooks.constructEvent(rawBody, signature, secret)` on the raw body,
  before parsing or acting. An unverified handler lets anyone mark an order paid (CWE-345).
- Dedupe on `event.id` (store processed ids): Stripe retries, and replays are possible within the
  tolerance window.
- Re-fetch the object from the API when the decision matters (amount, status), rather than trusting the
  event payload alone.

### Amounts and prices

- Amounts in the smallest currency unit, as integers, never floats.
- Prices come from Price IDs held on the server (environment or database), never from a client-sent
  amount or `price_id` the server does not allowlist. A checkout that takes `amount` from the request
  body sells anything for one cent.
- Fulfil on `checkout.session.completed` or `payment_intent.succeeded` received by the verified webhook,
  not on the success redirect, which the user controls.

### Idempotency and abuse

- `idempotencyKey` on every create (PaymentIntent, Customer, Refund) so a retry does not double-charge.
- Card testing: rate-limit and require auth or a challenge on endpoints that create PaymentIntents or
  SetupIntents; Radar rules on.
- Customer and subscription ids are looked up from the session user, never taken from the request
  (IDOR on `customerId` opens someone else's billing portal).
