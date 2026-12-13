# HTTP API design

Read when designing, extending or reviewing an HTTP API (REST, a route handler, an OpenAPI document), when
a change might break clients, or when choosing pagination, versioning, rate limiting or idempotency.

Sources (read 2026-12-13): Zalando RESTful API Guidelines <https://opensource.zalando.com/restful-api-guidelines/>
(rule numbers below are Zalando's); Google AIP-180 "Backwards compatibility" <https://google.aip.dev/180> and
AIP-158 "Pagination" <https://google.aip.dev/158>; RFC 9457 Problem Details (see [problem-json](problem-json.md));
RFC 9110 HTTP Semantics (methods, status codes, `Retry-After`); RFC 9745 `Deprecation` header (2025-03)
and RFC 8594 `Sunset` header; IETF drafts `draft-ietf-httpapi-ratelimit-headers` and
`draft-ietf-httpapi-idempotency-key-header` (both still drafts in 2026-12); Spectral 6.x and the Zalando
ruleset of baloise-incubator/spectral-ruleset; oasdiff 1.11 <https://github.com/oasdiff/oasdiff>.

## 1. Contract first

- Write or change the OpenAPI document before the code (API first, #100, #101), in the same pull request
  as the handler. It is the contract clients and reviewers read.
- Lint it: `scripts/api-lint.sh` (Spectral with this hub's ruleset, or the project's `.spectral.yaml`;
  `--zalando` adds the Zalando rules). Done when it exits 0.
- Diff it: `scripts/api-lint.sh --base main` runs `oasdiff breaking --fail-on ERR` against the version on
  `main`. A breaking change in a minor version fails.
- No OpenAPI document (a Next.js route handler, an internal endpoint)? The same rules apply by review;
  propose generating one (zod-to-openapi, utoipa, FastAPI) when the API has external clients.

## 2. Resources and URLs

- **Plural nouns, no verbs** in paths (#134, #141, #138): `POST /orders`, not `/createOrder`. An action
  that does not fit CRUD becomes a resource (`POST /orders/{id}/cancellations`) or, rarely, a documented
  sub-resource verb.
- **kebab-case** path segments (#129), **snake_case** query parameters (#130) and JSON properties (#118).
  Whatever the case convention, one per API, enforced by the linter.
- No trailing slash, no empty segment (#136). Nest at most two or three levels (#147); beyond that, a
  top-level resource with a filter.
- Identifiers are opaque strings to clients (UUIDv7, ULID, prefixed ids such as `ord_...`); never expose
  an auto-increment id that leaks volume or invites enumeration.
- Top-level JSON is always an object (#110), so fields can be added later.

## 3. Methods and status codes

| Method | Semantics | Success |
|---|---|---|
| `GET` | Read, safe, idempotent, cacheable | 200 |
| `POST` | Create or run a non-idempotent action | 201 + `Location`, or 202 for async |
| `PUT` | Replace, idempotent | 200 or 204 |
| `PATCH` | Partial update (JSON Merge Patch, RFC 7396) | 200 or 204 |
| `DELETE` | Remove, idempotent | 204 (also on a repeat) |

- Use the most specific status code (#220) and document every success and error response (#151):
  **every operation lists its 4xx** (400 validation, 401 unauthenticated, 403 forbidden, 404, 409
  conflict, 412 precondition, 422 semantic validation, 429). Clients code against what you document.
- **Errors are Problem JSON** (`application/problem+json`, RFC 9457, #176) and never carry a stack trace
  or an exception class (#177). Details: [problem-json](problem-json.md).
- A 404 for a resource the caller may not see (instead of 403) when existence itself is sensitive.

## 4. Compatibility and versioning

Within a major version, **no breaking change** (#106, AIP-180). Breaking, even when it "looks small":

- removing or renaming a field, path, parameter, enum value or operation (a rename is remove + add);
- making an optional request field required, or adding a required request field;
- changing a field's type or format (int to string, IPv4 to IPv6), a default value, or how defaults
  are serialised (omitted vs `null`);
- tightening validation (shorter max length, a stricter pattern) or loosening an output guarantee;
- changing pagination on an endpoint that returned everything (add pagination from the start, AIP-158);
- adding a value to a response enum clients switch on, unless the enum is declared extensible
  (`x-extensible-enum`, #112) and clients were told to handle unknown values.

Allowed: new optional request fields, new response fields, new operations, new resources. Clients must be
tolerant readers: ignore unknown fields (#108).

**Versioning strategy is an ADR decision**: media-type versioning (Zalando #114, `Accept:
application/vnd.acme.order+json;version=2`) or a URL prefix (`/v2/`, common for public APIs and easier to
route and cache). Zalando forbids URL versioning (#115); many public APIs use it. Pick one per API and
record why. Either way the spec carries a semver `info.version` (#116).

**Deprecation**: mark it in the spec (`deprecated: true`, #187), send `Deprecation` (RFC 9745) and
`Sunset` (RFC 8594) headers with a `Link` to the migration guide, monitor usage of the old shape (#188),
and remove only after clients have moved (#185).

## 5. Collections

- **Paginate every collection from day one** (#159, AIP-158). Prefer **cursor pagination** (#160): an
  opaque, URL-safe `cursor` or `page_token` (base64 of a JSON is not opaque enough: sign or encrypt it),
  a `limit` with a documented default and maximum (values above are clamped, negative ones are 400), and
  a `next` cursor that is absent at the end. Offset pagination skips or repeats rows under concurrent
  writes and gets slow on large offsets.
- Filtering, sorting and field selection with conventional parameters (#137): `?status=open&sort=-created_at`.
- `total_count` only when cheap and needed; it may be an estimate, documented as such.

## 6. Rate limiting and idempotency

- Return **429** with `Retry-After` (RFC 9110) and the `RateLimit` / `RateLimit-Policy` headers of the IETF
  draft (or the common `X-RateLimit-Limit`, `-Remaining`, `-Reset`), documented in the spec (#153).
- **Idempotency for unsafe retries**: `POST` endpoints that create money, orders or messages accept an
  `Idempotency-Key` header (#230, IETF draft). Same key and same body: replay the stored response. Same key,
  different body: 422 (or 409). Keys expire (24 h is common). The storage and outbox mechanics belong to
  `backend-data`.
- **Optimistic locking**: `ETag` on reads, `If-Match` on updates, 412 on a stale version (#182). Prevents
  lost updates between two editors.

## 7. Payloads

- Dates and times in RFC 3339 / ISO 8601 with a timezone (`format: date-time`, #169); durations ISO 8601.
- Money as an object `{ "amount": "12.30", "currency": "EUR" }` (#173) or integer minor units with the
  currency; never a float.
- Integers and numbers declare a `format` (`int32`, `int64`, `decimal`, #171). `int64` ids as strings for
  JavaScript clients.
- `null` and absent mean the same thing (#123); no `null` booleans (#122).
- Enums in UPPER_SNAKE_CASE (#240) or the project's convention, declared extensible when they will grow.

## 8. Choosing the style

REST over HTTP+JSON is the default for public and browser-facing APIs. GraphQL when many clients need
different shapes of a rich graph and you accept query-cost limiting and per-field authorisation. gRPC for
internal service-to-service calls with strict schemas and streaming. Server actions (Next.js) for a UI
talking to its own server, not as a public API. The choice is an ADR.

## 9. Review checklist

- [ ] The spec changed with the handler; `api-lint.sh` green.
- [ ] No breaking change against `main` (`api-lint.sh --base main`), or a new major version and an ADR.
- [ ] Every operation documents its 4xx; errors are `application/problem+json`; no stack trace.
- [ ] Every collection is paginated by cursor with a max `limit`.
- [ ] 429 with `Retry-After`; `Idempotency-Key` on money-moving `POST`.
- [ ] Authorisation checked per resource (IDOR), not only authentication: `security` reviews it.
