# Stack: Next.js UI

Shared stack reference (ADR 0038): each hub that declares `nextjs-ui` gets this file as
`references/stack-nextjs-ui.md`. One section per hub; read the one for the hub you are in.

## Frontend UI

Read when the project has `next` in `package.json` and the change touches `app/` pages, layouts or
components.

Sources: Next.js docs "Fonts", "Images", "Linking and navigating", "Metadata and OG images", "Loading UI
and streaming", "Error handling" (nextjs.org/docs/app, Next.js 16.x and 15.5.x, checked 2026-12-13);
React 19.2 docs (`useOptimistic`, `useFormStatus`, `<ViewTransition>` canary, checked 2026-12-13);
`next-themes` 0.4 (checked 2026-12-13); the user rules carried by the research (`next/image`,
`next/link`, the metadata API, Server Components by default).

### Server and client components

- Server Components by default: pages and layouts render on the server and ship no JavaScript.
  `"use client"` only on the leaf that needs state, effects, event handlers or browser APIs (a menu, a
  form, a theme toggle), not on the page.
- Pass serialisable props from server to client; keep data fetching in the server component and the
  interactive island small.

### Fonts: `next/font`

```tsx
import { Fraunces, Inter_Tight } from "next/font/google";
const display = Fraunces({ subsets: ["latin"], variable: "--font-display", display: "swap" });
const body = Inter_Tight({ subsets: ["latin"], variable: "--font-body", display: "swap" });
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="en" className={`${display.variable} ${body.variable}`} suppressHydrationWarning>
    <body className="font-sans antialiased">{children}</body></html>;
}
```

Fonts are downloaded at build time and self-hosted (no request to Google at runtime), with a
size-adjusted fallback that avoids layout shift. Expose them as CSS variables and map them in the tokens
(`--font-sans: var(--font-body)`). `next/font/local` for licensed files. Load only the weights and subsets
you use. Choosing the pair is the direction's job, not the template's.

### Images: `next/image`

- Every image through `<Image>` (never `<img>`): width and height, or `fill` inside a sized parent with
  `sizes`, so space is reserved and responsive sources are generated.
- `priority` (Next 15) or `preload` (Next 16) only for the above-the-fold hero; the rest lazy-loads.
- Remote images need `images.remotePatterns` in `next.config`; dark-mode variants of logos with two
  images and `dark:hidden` / `hidden dark:block`, or a `<picture>` via `getImageProps()`.

### Navigation: `next/link`

Internal navigation with `<Link href>` (never `<a href="/…">` nor `router.push` from a button's click):
prefetching, client transitions and a real link for new tabs. Active state from `usePathname()` with
`aria-current="page"`. Filters and tabs go in the URL with `useSearchParams` and `router.replace`, or
`nuqs`, so refresh and Back work.

### Metadata

`export const metadata` or `generateMetadata()` in `page.tsx` and `layout.tsx` (title template, description,
Open Graph), never a manual `<head>`. Theme colour per scheme through `export const viewport = {
themeColor: [{ media: "(prefers-color-scheme: light)", color: "…" }, { media: "(prefers-color-scheme:
dark)", color: "…" }] }`. SEO depth belongs to the `gtm` hub.

### States as files

- `loading.tsx` next to a page renders its skeleton instantly while the server component streams; finer
  boundaries with `<Suspense fallback={<RowsSkeleton />}>` around the slow part only.
- `error.tsx` (a client component with `reset()`) is the error state with a "Try again" button;
  `not-found.tsx` with `notFound()` for missing records; `global-error.tsx` for the root layout.
- Empty states are ordinary UI in the page: design them, do not leave them to `null`.
- Forms with Server Actions: `useFormStatus` for the busy button, `useActionState` for field errors,
  `useOptimistic` for optimistic lists with rollback on error.

### Theme without a flash

`next-themes` sets the class before paint from an inline script; wrap the app in its provider in the
root layout (a client component), add `suppressHydrationWarning` to `<html>`, and render theme-dependent
UI (the toggle's icon) only after mount to avoid a hydration mismatch.

### Pitfalls

- `"use client"` at the top of a page turns the whole tree into client JavaScript.
- Dates formatted differently on server and client (time zone, locale) cause hydration errors: pass a
  locale and time zone to `Intl.DateTimeFormat`, or format on one side only.
- `h-screen` in the root layout hides content behind mobile toolbars: `min-h-dvh`.
- Screenshots of `next dev` include the dev indicator and slower first loads; for the final shots, run
  `next build && next start` or hide the indicator (`devIndicators: false`).
