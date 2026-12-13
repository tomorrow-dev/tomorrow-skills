---
name: testing
description: Write and run tests that prove behaviour - test-first (red, then green), each at the lowest level that can carry it, plus property-based, mutation, end-to-end (Playwright) and flaky-test work. Use when implementing a behaviour or a ticket's acceptance criteria, fixing a bug (a failing test first), adding, reviewing or repairing tests, editing *.test.*, *.spec.*, tests/, e2e/, __tests__/, supabase/tests/, or a vitest, jest, playwright, pytest or cargo test setup, and on "TDD", "ajoute des tests", "écris les tests", "test flaky", "mutation testing", "property-based", "tests RLS", "test du webhook". Not for finding the cause of a failure (debug), claiming a change is done (verify), CI pipeline setup (ci-cd), load tests or benchmarks (perf), A/B tests (product-analytics), or writing RLS policies or webhook handlers themselves (backend-data).
invocation: auto
stacks: [nextjs-vitest, supabase, stripe, rust]
---

# Testing

A test is worth its upkeep only if it fails when the behaviour breaks and passes when the code changes
without changing behaviour. **A test you never saw fail proves nothing**: it may not run, may assert
nothing, or may pass whatever the code does. "Too simple to test" is where the off-by-one lives; the test
costs a minute, and it is the specification the next person reads.

## The loop (test-first)

1. Name the behaviour as a test before writing code: one acceptance criterion, one bug, one rule. Done
   when you can say the test's name and its seam (function, endpoint, command, page).
2. **Red.** Write the smallest test, run it, and watch it fail for the expected reason (an assertion on
   the behaviour, not a typo or a missing import). Done when the failure message describes the gap.
3. **Green.** The simplest code that passes. Nothing speculative. Done when that test passes.
4. Refactor with the tests green, then the next criterion. Done when every criterion has a test seen red,
   then green.
5. Run the **full suite**, not just your file, and name every failure, yours or not. Done when it exits 0
   or each remaining failure is reported with its cause.

A test written after the code (inherited code, a spike you keep): break the code on purpose (revert the
fix, flip the condition) and watch the test go red, then restore it. Method: [tdd](references/tdd.md).

## By kind of change

- **A bug:** no fix without a root cause. The first commit-worthy artefact is a test that reproduces it
  and fails; it stays as the regression test. If the cause is unknown, `debug` first.
- **A refactor:** characterization tests through the public seam first, green before and after; the
  restructuring itself is `code-quality`.
- **UI and glue:** one integration or end-to-end scenario per criterion; unit tests only where logic hides.

## Tests worth keeping

- **Lowest level that can carry it**, mostly integration: real collaborators you own, fakes only at
  boundaries you do not own (network, clock, payment API, email). Mocking your own module tests the mock.
  Levels, doubles, coverage: [levels](references/levels.md).
- **Behaviour, not implementation:** breaks only when a promise breaks. Named after the behaviour.
- **No tautology:** write expected values out; never recompute them the way the code does.
- **No 100% coverage target.** Coverage shows what ran, not what was checked; mutation testing measures
  that. Critical logic: Stryker (`thresholds` high 80, low 60, set `break`), `cargo mutants --in-diff`,
  on the diff only. [mutation](references/mutation.md).
- **Properties** for parsers, serializers, money, sorting: name one of the seven patterns; every
  encode/decode pair gets a round-trip property (`fast-check`, Hypothesis, `proptest`), seed printed on
  failure. [property-based](references/property-based.md).

## End-to-end and flaky

- Playwright: `getByRole`/`getByLabel` locators, web-first assertions (`await expect(loc).toBeVisible()`,
  never `expect(await loc.isVisible())`), no `waitForTimeout`, an auth setup project, isolated data,
  `trace: 'on-first-retry'`, `--shard` on CI, `no-floating-promises` lint.
  [e2e-playwright](references/e2e-playwright.md).
- **Retries detect flakiness; they never fix it.** A flaky test is a bug with a root cause (shared state,
  time, order, async, network). Reproduce with `--repeat-each`; if it cannot be fixed now, quarantine it
  with a ticket and an owner, never a silent retry or `.skip`. [flaky](references/flaky.md).

## Stacks

When the project uses one, read its section (copied into this skill at build time):
`references/stack-nextjs-vitest.md` (Vitest, React Testing Library, Server Actions, route handlers, MSW),
`references/stack-supabase.md` (pgTAP under `supabase test db`, RLS tested as two users with
`set local role authenticated` and `request.jwt.claims`, inside `begin`/`rollback`),
`references/stack-stripe.md` (webhook tests with a payload signed by `generateTestHeaderString`, a bad
signature answering 400, a replayed `event.id` processed once), `references/stack-rust.md`
(`#[cfg(test)]`, `cargo nextest`, `proptest`, `cargo mutants`).

## Scripts

- `scripts/detect-test-runner.sh [dir]`: each runner found, with its full-suite and one-file commands.
- `scripts/lint-test-smells.sh [files...]`: focused or reason-less skipped tests, hard waits,
  `expect(await ….isVisible())`, mocks of your own modules, tautologies. Exit 1 on a finding.
- `scripts/mutate-diff.sh <base> [--dry-run]`: mutation testing on the source files changed since `<base>`.

## Where to read more

| Situation | Read |
|---|---|
| The red-green loop, a bug, a refactor, a spike, a test written late | [tdd](references/tdd.md) |
| Which level, what to mock, coverage, contract tests | [levels](references/levels.md) |
| Running one test, the full suite, reading the result | [running](references/running.md) |
| Parsers, serializers, invariants, generators, shrinking | [property-based](references/property-based.md) |
| "Are these tests good enough?", surviving mutants | [mutation](references/mutation.md) |
| Browser journeys, locators, auth, traces, sharding | [e2e-playwright](references/e2e-playwright.md) |
| A test that passes and fails on the same code | [flaky](references/flaky.md) |
| Reviewing tests, smells the lint reports | [test-smells](references/test-smells.md) |
| "Too simple to test", "I'll add tests later", "just retry it" | [rationalisations](references/rationalisations.md) |

**No "done" without proof**: the suite ran after the last edit and its output says it passes. Every line
of [checklist.md](checklist.md) holds before "done". Domain map: [coverage](references/coverage.md).
