# Test levels, doubles and coverage

Read when choosing where a test goes, what to fake, or when someone asks for a coverage target.

Sources: Ham Vocke, "The Practical Test Pyramid" (martinfowler.com/articles/practical-test-pyramid.html,
2018, re-read 2026-12); Kent C. Dodds, "Write tests. Not too many. Mostly integration."
(kentcdodds.com/blog/write-tests, re-read 2026-12) and the testing trophy; Martin Fowler, "Mocks Aren't
Stubs" (2007) and "TestDouble" (2006); Google Testing Blog, "Test Sizes" (2010); Pact docs (docs.pact.io,
consumer-driven contracts, read 2026-12).

## Contents

1. The levels
2. Push each test down
3. Test doubles: what to fake
4. Coverage
5. Contract tests
6. Speed budget

## 1. The levels

| Level | Exercises | Typical tools | Cost |
|---|---|---|---|
| Static | Types, lint | `tsc --noEmit`, ESLint, `cargo clippy` | Free, every save |
| Unit | One module's logic, no I/O | Vitest, Jest, pytest, `cargo test` | Milliseconds |
| Integration | Several real modules, a real database or HTTP layer | Vitest with a test DB, Testcontainers, `supabase test db`, `reqwest` against a spawned server | Tens of ms to seconds |
| Contract | The shape two services agree on | Pact, schema tests on OpenAPI | Seconds |
| End-to-end | The deployed app through its UI or public API | Playwright | Seconds each, the flakiest |

The pyramid (many unit, few E2E) and the trophy (mostly integration) agree on the point that matters:
each test sits at the lowest level that can carry the behaviour, and high-level tests stay few because
they are slow and brittle. For a typical web app, most value is in integration tests that hit real code
and a real database, with E2E only for the critical journeys (sign-up, checkout, the one flow that pays).

## 2. Push each test down

Ask of every test: could a lower level catch the same bug? A validation rule tested through the browser
belongs in a unit test of the validator; the E2E test only checks the error shows up once. Duplicating
the same assertion at every level multiplies upkeep without catching more.

Push up when the bug lives in the wiring: a route that is not registered, a missing migration, a
middleware order, an RLS policy. A unit test with the database mocked cannot see those.

## 3. Test doubles: what to fake

Fake only boundaries you do not own and cannot run cheaply: third-party HTTP APIs, payment providers,
email and SMS, the clock, randomness, the filesystem when it is incidental. Use the real thing for code
you own, and for your database when it runs locally (a container or the stack's local runner).

- **Stub:** returns canned answers. **Fake:** a working light implementation (in-memory repository).
  **Spy:** records calls. **Mock:** asserts on calls. Prefer fakes and stubs; assert on outcomes, not on
  calls, unless the call is the behaviour (an email was sent).
- **Mocking your own module** (`vi.mock('./price-calculator')`, `jest.mock('../repo')`) couples the test
  to the call graph: rename or inline the collaborator and the test breaks while the behaviour holds,
  or the real collaborator breaks and the test stays green. `scripts/lint-test-smells.sh` flags it.
- **Wrap what you do not own** behind a thin adapter you own, then fake the adapter in unit tests and
  test the adapter itself against the real service, or a recorded one, in a few integration tests.
- Fake the network at the network layer (MSW, `page.route`, `wiremock`) rather than the client library,
  so the code under test runs its real serialisation.
- Control time and randomness by injection or the runner's fake timers (`vi.useFakeTimers()`,
  `vi.setSystemTime()`), never by sleeping.

## 4. Coverage

No 100% target. A coverage percentage counts lines that ran, not lines whose result was checked: a test
with no assertion covers everything it calls. Teams chasing a number write tests for getters and skip
the hard branch. Use coverage to find untested code worth a test, and mutation testing (`mutation.md`)
to measure whether tests check anything. A ratchet (coverage may not drop on changed files) is fine; a
global floor is a vanity metric.

## 5. Contract tests

Between services you own on both sides, a consumer-driven contract (Pact) or a shared schema test
(OpenAPI, JSON Schema validated in both test suites) replaces most cross-service E2E tests. Against a
third-party API, record its real responses once and test the adapter against them; refresh the recording
when the provider's API version changes.

## 6. Speed budget

The unit and integration suite should run locally in under a few minutes, or people stop running it.
When it grows: parallelise (runner workers, `cargo nextest`), share expensive setup per file not per
test, move slow cases down a level, and shard E2E on CI. Never speed it up by deleting the assertion.
