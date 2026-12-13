# Stack: Next.js with Vitest

Shared stack reference (ADR 0038): each hub that declares `nextjs-vitest` gets this file as
`references/stack-nextjs-vitest.md`. One section per hub; read the one for the hub you are in.

## Testing

Read when the project has `next` and `vitest` in `package.json`.

Sources: Next.js "Testing: Vitest" and "Testing: Playwright" guides (nextjs.org/docs/app/guides/testing,
Next.js 15/16, read 2026-12); Vitest docs (vitest.dev, Vitest 3.2, read 2026-12); React Testing Library
docs (testing-library.com, RTL 16); MSW docs (mswjs.io, MSW 2, read 2026-12).

### Setup

```ts
// vitest.config.mts
import { defineConfig } from "vitest/config";
import react from "@vitejs/plugin-react";
import tsconfigPaths from "vite-tsconfig-paths";

export default defineConfig({
  plugins: [tsconfigPaths(), react()],
  test: {
    environment: "jsdom",          // or happy-dom; "node" for server-only tests
    setupFiles: ["./vitest.setup.ts"], // @testing-library/jest-dom/vitest, MSW server lifecycle
    restoreMocks: true,
    exclude: ["e2e/**", "node_modules/**"], // Playwright specs run with playwright, not vitest
  },
});
```

Split environments with `test.projects` (Vitest 3) when server code needs `node` and components need
`jsdom`. Run with `vitest run`; plain `vitest` watches and never exits.

### What to test where

| Code | Level | How |
|---|---|---|
| Pure logic in `lib/` | Unit | Plain Vitest, no DOM |
| Client components | Integration | RTL `render`, `screen.getByRole`, `userEvent`; assert what the user sees |
| Synchronous Server Components | Integration | Call the component as a function or render it; keep logic in testable functions |
| `async` Server Components | E2E | Vitest does not support them yet (Next.js docs, 2026-12): cover with Playwright |
| Route handlers (`app/**/route.ts`) | Integration | Import `POST`/`GET`, call with `new Request(url, { method, body, headers })`, assert on the `Response` |
| Server Actions | Integration | Call the exported action with a `FormData`; mock `next/headers` and `next/cache` only, they are framework boundaries |
| Middleware | Integration | Call it with a `NextRequest`; check the redirect or rewrite |
| Data access layer (DAL) | Integration | Against a real test database; assert the authorisation check, not only the happy path |
| Pages and journeys | E2E | Playwright against `next build && next start`, not the dev server |

### Mocks

- Network: MSW (`setupServer` in `vitest.setup.ts`, `server.use(http.get(...))` per test). Unhandled
  requests set to `"error"` so a missing handler fails loudly.
- Framework boundaries you do not own: `vi.mock("next/navigation")`, `vi.mock("next/headers")`,
  `vi.mock("server-only", () => ({}))`.
- Your own modules (`vi.mock("@/lib/…")`, `vi.mock("./…")`): no. Use the real module; fake at its own
  boundary instead.
- Time: `vi.useFakeTimers()` and `vi.setSystemTime(new Date("2026-01-01T00:00:00Z"))`.

### Mutation and coverage

`@stryker-mutator/core` with `@stryker-mutator/vitest-runner` (`"testRunner": "vitest"`). Coverage with
`vitest run --coverage` (`@vitest/coverage-v8`), used to find gaps, not as a target.

### Pitfalls

- Environment variables: Vitest does not load `.env.local` like Next.js does; use `loadEnv` in the
  config or set them in the setup file. Never real secrets in tests.
- `"use server"` files imported in a jsdom test pull server-only code: keep the logic in a plain module
  and test that.
- A component test that passes on `getByTestId` but has no accessible name hides an a11y bug: prefer
  `getByRole`.
