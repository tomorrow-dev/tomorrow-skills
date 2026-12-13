# Authentication and authorization

Read when the change touches login, signup, password reset, sessions, tokens, roles, ownership checks,
invitations, multi-tenancy or CSRF.

Sources (read 2026-12-13): OWASP Cheat Sheets <https://cheatsheetseries.owasp.org/> (Authentication,
Authorization, Password Storage, Session Management, Cross-Site Request Forgery Prevention, JSON Web Token,
Insecure Direct Object Reference Prevention, Forgot Password); OWASP ASVS 5.0.0 V6-V10; NIST SP 800-63B
rev. 4 (passwords, 2025); research `skills-veille-2026-12.md` §4.13.

## 1. Authorization: on the server, per object, in the query

The most common serious bug in web apps is a check that exists for "logged in" but not for "allowed to
touch this record". Every handler that takes an id answers three questions on the server:

1. Who is the caller? (from the verified session, never from a body field or a header the client sets)
2. Does this record belong to them, or to their tenant, or does their role allow it?
3. Is that check in the same query that fetches or writes the record?

```ts
// IDOR (CWE-639): any logged-in user reads any invoice
const inv = await db.invoice.findUnique({ where: { id } });
// fixed: ownership in the query, 404 on miss (do not reveal existence)
const inv = await db.invoice.findFirst({ where: { id, customerId: session.user.id } });
if (!inv) notFound();
```

- **IDOR test**: as user B, request user A's id on every new route (read, update, delete, list filters,
  exports, file URLs). Expect 404 or 403. Write it as a test.
- Deny by default: a new route without an explicit policy is closed. Centralise policy in one module
  (a data access layer, a policy function, RLS) so a route cannot forget it.
- Roles and tenant ids come from the server-side session or database, not from JWT claims the client can
  mint, nor from user-editable metadata.
- Vertical escalation: admin routes check the role on the server even when the UI hides the button.
- Writes: check ownership of the target and of every referenced id (moving a task into someone else's
  project is an IDOR on `projectId`).
- Lists and search: the tenant filter applies to counts, exports and autocomplete too.
- Unguessable ids (UUIDs) reduce enumeration; they do not replace the check.

## 2. Passwords

- Hash with **Argon2id** (memory 19 MiB or more, iterations 2, parallelism 1, the OWASP minimum) or
  scrypt; bcrypt (cost 10+) only for legacy, minding its 72-byte limit. Never a fast hash, never
  encryption.
- Length 8 minimum with MFA, 15 without (NIST 800-63B rev. 4); allow 64+ characters and all Unicode; no
  composition rules; check against breached-password lists.
- Same response and timing for unknown user and wrong password; lockout or progressive delay per account
  and per IP on login, reset and MFA endpoints (here a missing rate limit is a finding).
- Reset tokens: random 128 bits or more, single use, expire in under an hour, stored hashed, invalidate
  sessions on reset. The reset link uses a configured base URL, not the `Host` header (CWE-640).

## 3. Sessions and cookies

- Session cookie: `HttpOnly`, `Secure`, `SameSite=Lax` (or `Strict`), `Path=/`, the `__Host-` prefix
  where possible. Session id from a CSPRNG, 128 bits or more.
- **Regenerate the session id at login** and at privilege change (session fixation, CWE-384). Invalidate
  it server-side at logout and on password change.
- Idle and absolute timeouts. Re-authenticate before changing email, password, MFA or payout details.

## 4. Tokens (JWT, API keys)

- Verify the signature with a pinned algorithm list (`algorithms: ['RS256']`); reject `none`; check
  `exp`, `nbf`, `iss`, `aud`. `decode` is not `verify`.
- Short-lived access tokens, rotating refresh tokens with reuse detection. Do not keep JWTs in
  `localStorage` when an HttpOnly cookie is possible.
- API keys: shown once, stored hashed, scoped, revocable, prefixed so a secret scanner recognises them.

## 5. OAuth and OIDC

Authorization code flow with PKCE; `state` checked; `nonce` for OIDC; exact redirect URI match; verify the
ID token; link accounts by verified email only.

## 6. CSRF

Cookie-authenticated state-changing requests need protection: `SameSite` cookies plus an Origin or
`Sec-Fetch-Site` check, or a synchronizer token. Never change state on `GET`. Frameworks differ: Next.js
server actions compare Origin and Host; Next.js route handlers do not, so a `POST` route handler with
cookie auth needs its own check (see the Next.js stack reference).

## 7. MFA and recovery

TOTP or WebAuthn; recovery codes hashed and single use; MFA reset is as strong as login; do not let a
password reset alone disable MFA.

## Red flags

- `if (user.role === 'admin')` where `user` came from the request body.
- An `id` param used in a query without the caller's id next to it.
- `getSession()` trusted on the server without verifying the token (see the Supabase stack reference).
- "The UI never shows that button": the API still answers.
