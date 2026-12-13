# Flaky tests

Read when a test passes and fails on the same code, when CI is "green on rerun", or when someone wants
to add retries or skip a test to unblock a merge.

Sources: John Micco, "Flaky Tests at Google and How We Mitigate Them" (testing.googleblog.com/2016/05,
re-read 2026-12, with its comments); Luo et al., "An Empirical Analysis of Flaky Tests" (FSE 2014, root
cause categories); Playwright "Retries" (playwright.dev/docs/test-retries, re-read 2026-12); pytest-rerunfailures
and Jest `retryTimes` docs (read 2026-12).

## Contents

1. Why it matters
2. Retries detect, they do not fix
3. Reproduce
4. Root causes and fixes
5. Quarantine
6. Order dependence and polluters

## 1. Why it matters

A flaky test teaches the team to ignore red. Once reruns are the reflex, a real regression that fails one
time in three gets rerun into green and ships. Google measured about 1.5% of test runs flaky and 16% of
tests showing some flakiness; the cost is mostly in trust. Treat a flaky test as a bug, in the test or in
the product: about a fifth of flaky failures turn out to be real concurrency bugs in the code.

## 2. Retries detect, they do not fix

A retry turns an intermittent failure into a signal: Playwright labels a test that passed on retry
**flaky**, not passed. Use that label to find flakiness, then fix it. Raising `retries` to make CI green,
wrapping a test in a retry loop, or bumping a timeout without knowing why are all ways to hide it.
No fix without a root cause applies to tests too.

## 3. Reproduce

Before changing anything, make it fail on demand:

- Repeat it: `playwright test x.spec.ts --repeat-each=50 --workers=4`; `vitest run x.test.ts
  --sequence.shuffle` in a loop; `pytest --count=50` (pytest-repeat) or `-p randomly`;
  `cargo test name -- --test-threads=1` versus the default to expose shared state.
- Stress the machine (more workers than cores, CPU throttling in the browser) to expose timing.
- Run it alone and in the full suite: passes alone and fails in the suite means order dependence (§6).
- Read the trace or logs of the failing run, not only the passing one.

Done when you can make it fail at a known rate, or have evidence of the condition that fails it.

## 4. Root causes and fixes

| Cause | Tell | Fix |
|---|---|---|
| Async wait | `sleep`, `waitForTimeout`, `expect(await …isVisible())`, missing `await` | Wait on the state: web-first assertions, `waitForResponse`, `findBy*`, `vi.waitFor`; lint `no-floating-promises` |
| Shared state | Passes alone, fails in suite; global, singleton, module cache, shared DB rows | Fresh data per test, unique ids, transaction rollback, reset mocks (`restoreMocks`) |
| Order dependence | Fails with shuffle or a different subset | Remove the dependency; find the polluter (§6) |
| Time | Fails near midnight, month end, DST, in another timezone | Fake the clock (`vi.setSystemTime`), set `TZ`, never `new Date()` in assertions |
| Randomness | Fails with some seeds | Fixed seed, print it on failure; properties replay seeds |
| Network and third parties | Timeouts, rate limits | Fake the boundary (`levels.md` §3); real calls only in a few contract tests |
| Concurrency in the product | Race, lost update, double submit | A real bug: write a deterministic test for it, fix the code |
| Resource leaks | Fails late in a run; open handles, ports in use | Close what the test opens; random free ports; `--detectOpenHandles` |
| Environment | Fails on CI only; fonts, locale, CPU speed | Pin the environment (container, `locale`, `timezoneId` in config) |

## 5. Quarantine

When the fix cannot land now, quarantine instead of retrying or deleting:

- mark it with the runner's skip or fixme and a reason that names the ticket
  (`test.fixme('flaky: race on toast, #412')`, `it.skip` with a comment carrying the issue link,
  `#[ignore = "flaky, #412"]`, `@pytest.mark.skip(reason="flaky #412")`);
- open the ticket with the owner, the failure rate, the trace and the suspected cause;
- keep running quarantined tests in a separate non-blocking job, so the fix can be verified;
- a quarantine without a ticket is a deletion. `scripts/lint-test-smells.sh` flags a skip with no
  reason or reference.

## 6. Order dependence and polluters

A test that fails only after another test ran has a polluter that leaks state. Bisect the set of tests
that ran before it: run the victim after the first half, then the second, and so on, until one test
remains. The `debug` hub owns the bisecting script; fix the polluter (it leaks), not the victim.
