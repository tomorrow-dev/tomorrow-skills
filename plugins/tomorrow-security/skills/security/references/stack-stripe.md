# Stack: Stripe

Shared stack reference (ADR 0038): each hub that declares `stripe` gets this file as
`references/stack-stripe.md`. One section per hub; read the one for the hub you are in.

## Testing

Read when testing a Stripe webhook handler, a checkout or subscription flow, or any code that calls the
Stripe API.

Sources: Stripe "Manage webhook endpoints" and signature verification (docs.stripe.com/webhooks,
docs.stripe.com/events/manage-webhook-endpoints, re-read 2026-12: raw body, `Stripe-Signature`,
duplicates by `event.id`); stripe-node `webhooks.generateTestHeaderString` (github.com/stripe/stripe-node,
`src/Webhooks.ts`, stripe-node 18-22, read 2026-12); Stripe CLI (`stripe listen`, `stripe trigger`,
docs.stripe.com/stripe-cli, CLI 1.4x); Stripe "Testing" (test cards, test clocks, docs.stripe.com/testing).

### Signed webhook fixtures

Test the real verification path: build a payload, sign it with the same secret the handler reads, and
call the handler. Do not mock `constructEvent`: a mocked verifier lets a handler that skips verification,
or parses the body before verifying, pass.

```ts
import Stripe from "stripe";
import { POST } from "@/app/api/stripe/webhook/route";

const stripe = new Stripe("sk_test_dummy");
const secret = "whsec_test_secret"; // test-only value, set as STRIPE_WEBHOOK_SECRET in the test env

function signed(event: object, opts: { secret?: string } = {}) {
  const payload = JSON.stringify(event);
  const header = stripe.webhooks.generateTestHeaderString({ payload, secret: opts.secret ?? secret });
  return new Request("http://test/api/stripe/webhook", {
    method: "POST", body: payload, headers: { "stripe-signature": header },
  });
}

test("fulfils a completed checkout once", async () => {
  const event = { id: "evt_1", type: "checkout.session.completed", data: { object: { id: "cs_1" } } };
  expect((await POST(signed(event))).status).toBe(200);
  expect((await POST(signed(event))).status).toBe(200); // replay: Stripe delivers at least once
  expect(await ordersFor("cs_1")).toHaveLength(1);
});

test("rejects a bad signature with 400", async () => {
  const res = await POST(signed({ id: "evt_2", type: "checkout.session.completed" }, { secret: "whsec_wrong" }));
  expect(res.status).toBe(400);
});
```

Another SDK without such a helper: sign `"<timestamp>.<payload>"` with HMAC-SHA256 keyed by the secret
and send the header `t=<timestamp>,v1=<hex digest>`, the scheme stripe-node's helper produces.

### What to cover

- Valid signature: handled, 2xx.
- Bad signature, missing header, a body re-serialised before verification: 400, nothing processed.
- Stale timestamp beyond the tolerance (300 s by default): rejected.
- The same `event.id` delivered twice: processed once (dedupe store).
- Out-of-order events (`invoice.paid` before `customer.subscription.created`): the handler fetches or
  tolerates, never corrupts state.
- Unknown event types: 2xx and ignored.

### Against Stripe itself

- Use test mode keys from the environment, never a live key, and never commit them.
- `stripe listen --forward-to localhost:3000/api/stripe/webhook` prints a CLI-specific `whsec_` secret;
  `stripe trigger checkout.session.completed` sends a real signed test event for an end-to-end check.
- Test cards (`4242 4242 4242 4242`, `4000 0000 0000 3220` for 3DS) in Playwright checkout journeys;
  mock Stripe's hosted pages only when the journey is about your app, not the payment.
- Test clocks for subscription renewals and trials instead of waiting or faking dates.
- Amounts in the smallest currency unit (integers); assert exact integers, never floats.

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
