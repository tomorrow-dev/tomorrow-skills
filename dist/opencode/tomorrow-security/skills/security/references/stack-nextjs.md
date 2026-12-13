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

## Accessibility (`a11y-ux`)

Versions: Next.js 16.x (App Router), React 19.2, `eslint-plugin-jsx-a11y` 6.10.2, `@axe-core/playwright`
4.14.1, Radix Primitives 1.x and shadcn/ui, checked 2026-12-13. Sources: Next.js docs "Accessibility"
(route announcer, ESLint) and "Metadata" (nextjs.org/docs, 2026-12); React 19 docs `useActionState`,
`useFormStatus` and form actions (react.dev, 2026-12); Radix "Dialog" accessibility notes
(radix-ui.com/primitives, 2026-12); research `skills-veille-2026-12.md` §4.8.

### Layout and routes

- `app/layout.tsx` renders `<html lang="en">` with the real language (3.1.1), and a skip link as the first
  focusable element: `<a href="#main" className="sr-only focus:not-sr-only">Skip to content</a>`, with
  `<main id="main">` in each page.
- Every route has a unique title: `export const metadata = { title: 'Billing' }` with
  `title: { template: '%s - Acme', default: 'Acme' }` in the root layout (2.4.2). On client navigation
  Next.js's route announcer reads `document.title` (then the first `h1`, then the path) to screen readers,
  so a missing title is announced as a URL.
- Check where focus lands after a client navigation that replaces the content around the link; when it is
  lost, focus the page's `h1` (`tabIndex={-1}`) in a client effect.
- `export const viewport` never sets `maximumScale: 1` or `userScalable: false`: it blocks pinch zoom
  (1.4.4).
- Internal navigation with `next/link` (an `<a>`, so open-in-new-tab works); never a `<button>` that calls
  `router.push`, never a button inside a link. Mark the current link with `aria-current="page"` from
  `usePathname()`.
- `next/image` requires `alt`: say what the image is for, `alt=""` when decorative.

### Forms with Server Actions

- `<form action={formAction}>` with `useActionState` returns `{ errors: { email?: string }, values }`;
  render each error with an id, `aria-invalid` and `aria-describedby` on its input.
- React 19 resets an uncontrolled form after an action: return the submitted values in the state and use
  them as `defaultValue`, or the user loses what they typed on a server error.
- Move focus to the first invalid field (or an error summary) in a `useEffect` keyed on the returned state.
- `useFormStatus()` in the submit button for the pending text ("Saving…"); keep the button focusable,
  ignore double submits instead of `disabled` before submit. The form works without JavaScript; keep it so.
- Announce the outcome in a `role="status"` region rendered in the layout from the start.

### Components

- shadcn/ui and Radix give dialogs, menus, tabs and comboboxes with the APG keyboard contract and focus
  return. Keep `DialogTitle` (visually hidden if needed) and `DialogDescription` (or
  `aria-describedby={undefined}` when there is none); Radix warns in development when they are missing.
- Icon buttons (`<Button size="icon">`) need `aria-label` or visually hidden text.
- Toasts (`sonner` or Radix Toast) use a polite live region; actions in a toast stay reachable elsewhere.
- Client components that attach `onClick` to a `div` are the usual regression; `jsx-a11y` catches most.

### Checks

- ESLint with `eslint-plugin-jsx-a11y` `recommended` (or `strict`) through the ESLint CLI; `next lint` is
  gone in Next.js 16, and `eslint-config-next` enables only a few of its rules.
- `@axe-core/playwright` on each key page and state in the Playwright suite, failing on Critical and
  Serious (`a11y-ux` hub, `references/audit.md` section 5); `scripts/audit-a11y.sh` against
  `next build && next start` or the preview URL.

## Architecture

Read when choosing how a Next.js App Router project reads and writes data, where server and client code
split, or whether an operation is a server action or a route handler.

Versions: Next.js 16.x and 15.5.x, React 19.2, checked 2026-12-13. Sources: Next.js docs "How to think about
data security in Next.js" <https://nextjs.org/docs/app/guides/data-security> (last updated 2026-11-11, re-read
2026-12-13), "Server and Client Components", "Server Actions"; Sebastian Markbåge, "How to Think About
Security in Next.js" (Vercel blog, 2023-10); research `skills-veille-2026-12.md` §4.3.

### One data access model, chosen once

The docs name three models and recommend picking one and not mixing them, so developers and auditors know
where to look:

| Model | For | Shape |
|---|---|---|
| External HTTP API | Existing large apps, separate backend teams | Server Components `fetch` the API with the user's token; zero trust in the Next.js layer |
| **Data Access Layer (DAL)** | **New projects (recommended)** | A `server-only` module that authorises and returns DTOs; components and actions call it |
| Component-level access | Prototypes only | Queries in Server Components; easy to leak rows to the client |

The choice is an ADR. Default to the DAL.

### The DAL

- A folder (`data/` or `lib/dal/`) whose modules start with `import 'server-only'`, so importing one from
  a client component fails the build.
- **Only the DAL touches the database client and `process.env` secrets.** Check: `grep -rnE
  "from '(@/lib/db|@prisma/client|drizzle-orm|@supabase/supabase-js|postgres|pg)'" app components | grep -v
  '^data/'` prints nothing (adapt the import names).
- **`getCurrentUser` (or `verifySession`) wrapped in React `cache()`**: verified once per request, read
  anywhere without passing the user down through props.
- **Minimal DTOs**: each function returns only the fields the caller renders, after the authorisation
  check (`canSeePhoneNumber(viewer, team)`), never a raw row. A Server Component's props reach the browser.
- Mutations go through the DAL too: the `"use server"` action stays thin (validate input, call the DAL,
  `revalidatePath`), the DAL re-checks session and ownership.
- Security details of the same layer (taint APIs, action arguments, CSRF, middleware): the `Security`
  section above, owned by the `security` hub.

### Server actions or route handlers

| Use | When |
|---|---|
| Server action | A mutation from this app's own UI (forms, buttons); progressive enhancement; no external client |
| Route handler (`app/api/**/route.ts`) | A public or third-party API, webhooks, non-`POST` methods, a mobile client, anything that needs an OpenAPI contract |

A route handler that serves other clients follows the hub's API rules: Problem JSON errors, cursor
pagination, documented 4xx, a spec linted by `scripts/api-lint.sh`.

### Server and client split

- Server Components by default; `"use client"` at the leaves that need state, effects or browser APIs.
  The client boundary is a public interface: its props are serialised and sent, so keep them small and
  typed to what the component renders.
- No mutation as a side effect of rendering (cookies, revalidation, writes): actions only.
- Feature folders under `app/` hold routes; domain logic lives outside `app/` (`data/`, `lib/<feature>/`)
  so it is testable without the router.
