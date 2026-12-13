# Reproduce

Read when the bug does not show up on demand: intermittent, only in production or CI, only for one
user, or buried in a large input.

Sources: obra/superpowers `systematic-debugging` phase 1 (github.com/obra/superpowers, read 2026-12);
Andreas Zeller, *Why Programs Fail* (2nd ed., 2009), chapters on reproduction and delta debugging;
Google SRE book, "Effective Troubleshooting" (sre.google/sre-book, read 2026-12).

## Why first

A bug you cannot trigger is a bug you cannot prove fixed. Every later step (hypothesis, regression test,
"it holds") needs a reproduction to stand on. Fixing a bug you never saw is a guess with a commit.

## Method

1. **Write down the exact report**: input, steps, expected and actual result, version or commit, OS,
   runtime and dependency versions, configuration, time, user or tenant. "Sometimes" gets a rate.
2. **Make it happen once**, by any means, then make it smaller: one command, one test, one request
   (`curl` with the exact body), one fixture. Done when one command shows it.
3. **Make it every time.** Pin what varies: seed the random generator, freeze the clock, fix the locale
   and time zone, run single-threaded, use the same data. If it still varies, see
   [flaky tests](flaky-tests.md).
4. **Shrink the input** (delta debugging): halve the input, keep the half that still fails, repeat; then
   remove lines, fields or steps one at a time. A 3-line reproduction explains more than a 3 MB one.
   Property-based testing frameworks shrink automatically once a property catches the bug.
5. **Turn it into a test** at the lowest level that can show it. That test becomes the regression test
   ([regression test](regression-test.md)).

## When it does not reproduce

- **Compare environments** line by line: versions (`node -v`, `rustc -V`, lockfile), environment
  variables, feature flags, data, region, browser. The bug lives in a difference.
- **Gather evidence instead of guessing**: the production log lines around the event, the request ID's
  trace, the exact payload, a core dump. Add logging at the component boundaries that the next
  occurrence will cross, ship it, and wait for the next occurrence. Say that you did so.
- **Reproduce the conditions, not the symptom**: the same data volume, the same concurrency, the same
  slow network (throttling), a cold cache, a full disk.
- Do not ship a speculative fix for a bug you could not reproduce and call it fixed. If a mitigation
  ships anyway, it is labelled as one, with how you will know whether it worked.

## Red flags

- "I can't reproduce it, but I think it's X, here is the fix."
- A reproduction that needs ten manual steps nobody wrote down.
- "Works on my machine" with no list of differences.
