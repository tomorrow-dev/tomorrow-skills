# Next.js

The shared Next.js reference (ADR 0038): each hub that declares `stacks: [nextjs]` gets this whole file;
read the section of the hub you are in.

## Security

Versions: Next.js 16.x and 15.5.x, React 19.2, checked 2026-12-13. Sources: Next.js docs "Data Security"
and "Server Actions and Mutations" <https://nextjs.org/docs/app/guides/data-security>; Sebastian Markbåge,
"How to Think About Security in Next.js" (Vercel blog, 2023-10); advisories CVE-2025-29927 (middleware
bypass, fixed in 15.2.3 and 14.2.25) and CVE-2025-55182 (React Server Components remote code execution,
2025-12, fixed in the patched React 19.0.1, 19.1.2, 19.2.1 and the matching Next.js releases); research
`skills-veille-2026-12.md` §4.13.

### Data access layer (DAL)

- Keep every database read and write in a server-only module (`import 'server-only'`) that checks the
  session and ownership itself and returns minimal DTOs, not raw rows. Components and actions call the
  DAL, never the ORM directly. One place to review, one place a route cannot forget.
- Verify the session in the DAL with `cache()` so each request checks it once: `verifySession()` reads the
  cookie, verifies it, and redirects or throws when it is missing.
- Return only the fields the UI needs: a Server Component passes its props to the client, so a full `user`
  row with `passwordHash` reaches the browser. React's `experimental_taintObjectReference` and
  `taintUniqueValue` can mark objects and tokens that must never cross.

### Server actions

- Every exported function of a `"use server"` file is a public `POST` endpoint, callable with any
  arguments, whether or not your UI calls it. Each one: validates its arguments with a schema, re-checks
  the session, and checks ownership of every id it touches. A page-level check does not protect the
  action.
- Arguments passed with `.bind(null, id)` are sent to the client and come back as sent: they are not
  encrypted and can be changed. Closed-over variables are encrypted, but treat them as untrusted too.
- The action's return value goes to the client: no secrets, no full rows.
- CSRF: actions only accept `POST` and Next.js compares `Origin` with `Host` (or `X-Forwarded-Host`);
  behind a proxy list trusted origins in `serverActions.allowedOrigins`, nothing wider.

### Route handlers (`app/**/route.ts`)

- No built-in CSRF check: a cookie-authenticated `POST`, `PUT`, `PATCH` or `DELETE` handler checks
  `Origin` against an allowlist (or uses a token), and `GET` handlers never change state.
- Same rules as actions: schema validation, session, ownership, minimal response.
- Webhooks read the raw body (`await req.text()`) for signature verification before parsing.

### Middleware (`middleware.ts`, renamed `proxy.ts` in Next.js 16)

- An optimistic first filter (redirect when no session cookie), not the authorization layer:
  CVE-2025-29927 let a crafted `x-middleware-subrequest` header skip it entirely. Re-check in the DAL.
- Match routes with an allowlist of public paths, not a denylist of private ones; a new private page is
  then protected by default.

### Secrets and the bundle

- `NEXT_PUBLIC_*` variables are inlined into client JavaScript at build time. A secret there is
  published; rotate it. Server secrets have no prefix and are read only in server code.
- `import 'server-only'` in modules that hold secrets or the DAL, so importing them from a client
  component fails the build.
- Scan the build output: the `security` hub's `scripts/secrets-scan.sh --dir .next/static`.

### Rendering

- `dangerouslySetInnerHTML` only with sanitised HTML (DOMPurify on the server, `isomorphic-dompurify`).
- `redirect()` and `<Link href>` with user input: relative paths or an allowlist (open redirect, CWE-601).
- `next/image` remote patterns: list exact hosts; a wildcard turns the image optimiser into an open proxy.
- Security headers (CSP with nonces, `frame-ancestors`, HSTS) set in `next.config` headers or the proxy.

### Upgrades

Stay on a patched minor: the RSC and middleware advisories of 2025 were exploited within days.
`tomorrow-skills audit` reports them when the lockfile pins a vulnerable version.
