# End-to-end tests with Playwright

Read when writing, reviewing or repairing a browser test, or setting up Playwright in a project.

Sources: Playwright "Best practices" (playwright.dev/docs/best-practices, re-read 2026-12), "Retries"
(playwright.dev/docs/test-retries, re-read 2026-12: `passed`/`flaky`/`failed`, `testInfo.retry`, serial
groups retried together), "Authentication" (playwright.dev/docs/auth), "Sharding", "Trace viewer";
currents-dev/playwright-best-practices-skill (github.com/currents-dev/playwright-best-practices-skill,
read 2026-12). Versions: `@playwright/test` 1.5x (2026-12).

## Contents

1. What earns an E2E test
2. Locators
3. Assertions
4. Isolation and data
5. Authentication
6. Network and third parties
7. Config for CI
8. Lint
9. Debugging a failure

## 1. What earns an E2E test

The journeys that would cost the most if they broke: sign-up and sign-in, checkout and payment, the core
create-read-update flow, permissions between two users. One scenario per acceptance criterion of such a
journey, written red first. Validation rules, formatting and branches go to lower levels (`levels.md`).

## 2. Locators

Locate as a user does, by role and accessible name, so the test also checks accessibility and survives
markup changes:

1. `page.getByRole('button', { name: 'Pay' })`, `getByRole('heading', { name: /order/i })`
2. `getByLabel('Email')`, `getByPlaceholder`, `getByText` for non-interactive content
3. `getByTestId('cart-total')` when no accessible handle exists (configure `testIdAttribute` once)

Avoid CSS chains and XPath: they break on a wrapper `div`. Narrow with `.filter({ hasText })` and
chaining (`page.getByRole('listitem').filter({ hasText: 'Milk' }).getByRole('button', { name: 'Remove' })`).
`npx playwright codegen <url>` suggests resilient locators.

## 3. Assertions

Web-first assertions retry until the condition holds or the timeout expires:

```ts
await expect(page.getByRole("status")).toHaveText("Saved");
await expect(page.getByRole("dialog")).toBeHidden();
await expect(page).toHaveURL(/\/orders\/\d+/);
```

`expect(await locator.isVisible()).toBe(true)` checks once, at whatever instant the line runs: the
classic source of flakiness. Same for `textContent()`, `count()`, `getAttribute()` inside `expect(await
…)`. `scripts/lint-test-smells.sh` flags these. Never `page.waitForTimeout(ms)`: wait for the state you
need (an assertion, `waitForResponse`, `waitForURL`). `expect.soft` keeps going after a failure when
several independent checks share one expensive setup.

## 4. Isolation and data

Each test gets a fresh browser context (cookies, storage) by default; keep it that way. Each test creates
the data it needs (through the API or a seed fixture), with unique names, and never depends on another
test's leftovers or order. Tests that must share state go in `test.describe.serial`, which retries the
whole group: a smell, use rarely.

## 5. Authentication

Sign in once in a setup project and reuse the storage state:

```ts
// playwright.config.ts
projects: [
  { name: "setup", testMatch: /.*\.setup\.ts/ },
  { name: "chromium", use: { ...devices["Desktop Chrome"], storageState: "playwright/.auth/user.json" }, dependencies: ["setup"] },
],
```

Keep `playwright/.auth/` in `.gitignore`: it holds live session cookies. One storage file per role when
permissions differ. Test the sign-in form itself in one dedicated test without the stored state.

## 6. Network and third parties

Do not test what you do not control: mock third-party calls with `page.route(url, route =>
route.fulfill({ json }))`, and test the real integration at a lower level against the provider's test
mode. Your own backend stays real in E2E; that is the point of the level.

## 7. Config for CI

```ts
export default defineConfig({
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? "50%" : undefined,
  reporter: process.env.CI ? [["html"], ["github"]] : "list",
  use: { trace: "on-first-retry", screenshot: "only-on-failure", baseURL: process.env.BASE_URL },
  webServer: { command: "pnpm start", url: "http://localhost:3000", reuseExistingServer: !process.env.CI },
});
```

- `forbidOnly` fails the run on a committed `test.only`.
- Retries on CI only, and a test that passes on retry is reported **flaky**, never as passed: treat it
  per `flaky.md`. `failOnFlakyTests: true` (or `--fail-on-flaky-tests`) makes the run fail on any flaky
  test once the suite is stable.
- `trace: "on-first-retry"` records the trace exactly when it is needed.
- Shard across machines with `npx playwright test --shard=1/4` and merge the blob reports
  (`npx playwright merge-reports`).
- On Linux CI install only the browsers you test: `npx playwright install chromium --with-deps`.

## 8. Lint

Enable `@typescript-eslint/no-floating-promises`: a missing `await` on an action or an assertion makes the
test race itself and pass by luck. Run `tsc --noEmit` over the tests. `eslint-plugin-playwright` adds
rules for `waitForTimeout`, focused tests and non-web-first assertions.

## 9. Debugging a failure

Open the trace (`npx playwright show-trace trace.zip`, or the HTML report): DOM snapshots, network and
console per step. Locally, `--ui` or `--debug`. Reproduce a suspected flake with `--repeat-each=20
--workers=4` on the single test before changing anything.
