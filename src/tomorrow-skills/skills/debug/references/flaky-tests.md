# Flaky tests: finding the cause

Read when a test fails sometimes with the same code: timing, races, waits, `sleep` in a test, a test that
fails only in CI. The policy side (retries in CI, quarantine, ticket, flakiness budget) lives in the
`testing` hub; this file is about finding and fixing the cause.

Sources: obra/superpowers `systematic-debugging` and its `condition-based-waiting.md`
(github.com/obra/superpowers, read 2026-12); Google Testing Blog, "Flaky Tests at Google and How We
Mitigate Them" (2016, read 2026-12); Playwright, "Auto-waiting" and "Test retries"
(playwright.dev/docs, Playwright 1.49, read 2026-12).

## Why

A flaky test is a real bug about half the time: in the code (a race, an unawaited promise, an order
assumption) or in the test. Retrying hides both. Every red run that people learn to ignore also
teaches them to ignore the next real failure.

## Make it fail on demand

- Run it many times: `npx playwright test x.spec.ts --repeat-each=50`, `pytest --count=50` (pytest-repeat), `cargo test x -- --test-threads=1` in a shell loop,
  `for i in $(seq 50); do cmd || break; done`. Note the failure rate before and after the fix.
- Stress what varies: CPU throttling, `--workers` up, a slow network, a busy machine (`stress-ng`),
  random order. A fail rate of 1 in 50 that becomes 1 in 2 under load is a timing bug.
- Classify it: **order** (fails only after others: [test pollution](test-pollution.md)),
  **timing** (waits, timeouts, animations, polling), **concurrency** (shared resource, parallel
  workers), **environment** (time zone, locale, clock, network, ports), **randomness** (unseeded data).

## Wait on conditions, never on time

`sleep(2000)` is either too long (slow suite) or too short (flaky on a busy CI). Wait for the condition
the test needs, with a timeout that only bounds the failure:

- Playwright: web-first assertions retry by themselves: `await expect(page.getByRole('status')).toHaveText('Saved')`;
  no `page.waitForTimeout`.
- Testing Library: `await screen.findByText('Saved')`, `await waitFor(() => expect(fn).toHaveBeenCalled())`.
- Elsewhere a poll: check the condition every few milliseconds, give up after a timeout with a message
  that names the condition and the last value seen.
- Timers in your code: fake timers (`vi.useFakeTimers()`, `jest.useFakeTimers()`) and advance them,
  rather than waiting in real time.
- A fixed delay is legitimate only when the behaviour under test is the delay itself (a debounce),
  and then with fake timers, with a comment saying so.

## Races in the code

When the test is right and the code races (two requests, a missing `await`, an event before its
listener), fix the code: await the promise, order the operations, make the operation idempotent. The
lint rule `@typescript-eslint/no-floating-promises` finds unawaited promises.

## Red flags

- `retries: 3` or a longer timeout added as the fix.
- `waitForTimeout`, `sleep`, `setTimeout` added to a test in the diff.
- "Passed on rerun" in a report as evidence.
