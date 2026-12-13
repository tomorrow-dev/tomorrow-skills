# Errors as Problem Details (RFC 9457)

Read when an HTTP API returns an error, when designing an error format, or when a handler leaks a stack
trace, a SQL message or an exception class.

Sources (re-read 2026-12-13): RFC 9457 "Problem Details for HTTP APIs" (2023-07, obsoletes RFC 7807)
<https://www.rfc-editor.org/rfc/rfc9457.html>; Zalando rules #176 (support Problem JSON) and #177 (no stack
traces); IANA "HTTP Problem Types" registry.

## 1. The format

Media type `application/problem+json`. All members are optional; use these:

| Member | Meaning |
|---|---|
| `type` | URI identifying the problem type; the primary identifier clients switch on. Absent means `about:blank` (no meaning beyond the status code). Prefer absolute URIs; clients do not dereference them automatically |
| `status` | The HTTP status code, advisory; it equals the response's status |
| `title` | Short summary of the type; the same for every occurrence (localisation aside) |
| `detail` | This occurrence, written to help the client fix it; clients do not parse it |
| `instance` | URI of this occurrence (a request id is fine) |

**Extension members** carry machine-readable data (`errors`, `balance`, `retry_after`). Clients ignore
extensions they do not know.

```json
HTTP/1.1 422 Unprocessable Content
Content-Type: application/problem+json

{
  "type": "https://api.example.com/problems/validation",
  "title": "The request is not valid",
  "status": 422,
  "detail": "2 fields are invalid",
  "instance": "/requests/01JF3Z8K2M",
  "errors": [
    { "pointer": "#/email", "detail": "must be an email address" },
    { "pointer": "#/quantity", "detail": "must be at least 1" }
  ]
}
```

## 2. Rules

- **One problem type per thing a client can do something about**: `validation`, `insufficient-funds`,
  `out-of-stock`, `rate-limited`. Each type has a stable URI and a page documenting it. Use `about:blank`
  only when the status code says it all (a plain 404).
- **Several problems of one type**: an extension array (`errors`) with a JSON Pointer each. Problems of
  different types: return the most relevant one; no generic "batch" type (RFC 9457 §3).
- **Nothing that helps an attacker**: no stack trace, exception class, SQL, file path, internal host or
  library version in any member (RFC 9457 §5, Zalando #177). Log those server-side with the `instance` id
  so support can find them.
- **The same shape everywhere**: one error handler (middleware, an error boundary in the route layer)
  builds every problem; handlers throw typed domain errors and never format responses themselves.
- **5xx bodies are generic**: `title` and `instance` only; the detail goes to the logs.
- Document every problem response in the OpenAPI document under `application/problem+json`
  (`scripts/api-lint.sh` rule `error-response-problem-json`).

## 3. Mapping domain errors

| Domain error | Status | `type` suffix |
|---|---|---|
| Input fails schema validation | 400 or 422 | `validation` |
| Not authenticated | 401 (+ `WWW-Authenticate`) | `about:blank` |
| Authenticated, not allowed | 403 (404 when existence is secret) | `forbidden` |
| Not found | 404 | `about:blank` |
| State conflict, duplicate | 409 | `conflict` |
| Stale `If-Match` | 412 | `precondition-failed` |
| Same `Idempotency-Key`, different body | 422 | `idempotency-key-reused` |
| Rate limited | 429 (+ `Retry-After`) | `rate-limited` |
| Bug, dependency down | 500, 502, 503 | `about:blank`, detail in logs only |

## 4. Implementations (checked 2026-12)

Spring 6+ `ProblemDetail`, ASP.NET Core `ProblemDetails`, FastAPI with a custom exception handler; in Rust,
one `IntoResponse` impl (axum) or `ResponseError` impl (actix-web) for the API error enum. In a Next.js route handler,
return `Response.json(problem, { status, headers: { 'Content-Type': 'application/problem+json' } })` from
one helper.
