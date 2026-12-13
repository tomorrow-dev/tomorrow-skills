# Coverage: testing

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 3.1, 3.2 row 8,
3.3, 4.5 and 5) that falls to this hub, each stack it names and each common failure, to where it lives,
or why it is left out.

Sources: the research above (2026-12), ADR 0038, and the sources each reference cites.

## Practices of section 4.5

| Practice | Where |
|---|---|
| Red before green, failing for the expected reason | SKILL.md loop step 2, tdd.md §3, checklist.md |
| Run the full suite afterwards and name every failure | SKILL.md step 5, running.md "Reading the result", checklist.md |
| Push each test to the lowest level that can carry it; mostly integration | SKILL.md, levels.md §1-2 |
| Mock only boundaries you do not own | SKILL.md, levels.md §3, `lint-test-smells.sh` (`own-module-mock`), stack-nextjs-vitest |
| No 100% coverage target | SKILL.md, levels.md §4, rationalisations.md |
| Mutation testing on critical code, thresholds 80/60, `break` set, incremental on the diff | SKILL.md, mutation.md, `scripts/mutate-diff.sh`, `tests/test-testing.sh` |
| Property tests name one of Wlaschin's 7 patterns | property-based.md §2 |
| Every serializer has a round-trip property | SKILL.md, property-based.md §2, checklist.md, stack-rust |
| No tautological assertions | SKILL.md, property-based.md §6, test-smells.md, `lint-test-smells.sh` (`tautology`) |
| Playwright role locators | SKILL.md, e2e-playwright.md §2 |
| Web-first assertions; no `expect(await` | SKILL.md, e2e-playwright.md §3, `lint-test-smells.sh` (`non-retrying-assert`), checklist.md |
| `no-floating-promises` | SKILL.md, e2e-playwright.md §8 |
| Auth setup project | SKILL.md, e2e-playwright.md §5 |
| `trace: on-first-retry`, sharding | SKILL.md, e2e-playwright.md §7 |
| Retries detect flakiness, never hide it; quarantine plus a ticket | SKILL.md, flaky.md §2, §5, `lint-test-smells.sh` (`skip-no-reason`), checklist.md |
| Project instruction files state the command to run one test file | running.md, checklist.md, `scripts/detect-test-runner.sh` |

## Row 8 of section 3.2 (references, scripts, checklist, evals)

| Item | Where |
|---|---|
| tdd.md, levels.md, property-based.md, mutation.md, e2e-playwright.md, flaky.md | references/ (plus running.md, test-smells.md, rationalisations.md) |
| stack-nextjs-vitest, stack-supabase (RLS tests), stack-stripe (signed webhook fixtures), stack-rust | `src/_stacks/*.md` "Testing" sections, `stacks:` in SKILL.md |
| `detect-test-runner.sh`, `lint-test-smells.sh`, `mutate-diff.sh` | scripts/, tested by `tests/test-testing.sh` |
| Done: red seen before green; full suite run; no internal mocks; no `expect(await` | checklist.md |
| Eval: "too simple to test" pressure | evals/evals.json (`pressure-too-simple`) |

## Absorbed skill and section 3.3

| Item | Where |
|---|---|
| `tdd` skill: seams, behaviour not implementation, no tautology, named tests, the loop, by kind of change, commit once green | tdd.md (the old SKILL.md, extended), SKILL.md |
| Refactor-only mode, characterization tests (spec 0001) | SKILL.md, tdd.md §4 |
| Abuse tests first for security-relevant code (v1 changelog) | tdd.md §4 |
| A new journey gets its E2E test red first (v1 changelog) | tdd.md §4, e2e-playwright.md §1 |

## Section 3.1 and 5 mechanisms

| Mechanism | Where |
|---|---|
| Iron laws (root cause, proof, secrets) | SKILL.md (root cause for bugs, proof at the end), stack-stripe (test keys from the environment), e2e-playwright.md §5 (`.auth/` ignored) |
| Symptom to reference table | SKILL.md "Where to read more" |
| Scripts as oracle, `--help`, exit codes, missing tool skipped cleanly | scripts/ (exit 3 on a missing mutation tool) |
| Rationalisation tables and red flags, pressure evals | rationalisations.md, tdd.md §6, evals/evals.json |
| Versioned rules with dates | every reference's Sources line; stack files |
| Provider and harness agnostic core | SKILL.md names commands and files only; Tomorrow Code specifics in harness/tmrw.md |

## Common failures

| Failure | Where |
|---|---|
| Test never seen red; written after and passing at once | tdd.md §4, rationalisations.md |
| Watch mode hangs the session (`vitest` without `run`) | running.md, stack-nextjs-vitest |
| "0 tests" or a filter typo reads as green; skipped counts ignored | running.md |
| "Pre-existing failure" claimed without proof | running.md, rationalisations.md |
| Snapshot updated blindly | test-smells.md, rationalisations.md |
| Async Server Components unit-tested | stack-nextjs-vitest (E2E instead) |
| RLS bypassed by the service role in tests; `update` without `with check` | stack-supabase |
| Webhook verifier mocked; body parsed before verification; replayed event processed twice | stack-stripe |
| Bare `#[ignore]`, `should_panic` without `expected`, nextest skipping doc tests | stack-rust |
| Order-dependent tests, polluters | flaky.md §6 |

## Left out

| Practice | Why |
|---|---|
| Finding the cause of a failing test, bisecting a regression, `find-polluter.sh` | `debug` owns root-cause tracing and its scripts; flaky.md links to it |
| Claiming done, mapping acceptance criteria to evidence | `verify` |
| Running tests in CI pipelines (workflow files, caching, matrix) | `ci-cd`; only Playwright's own CI config is here |
| Load, stress and benchmark tests | `perf` |
| Accessibility audits (axe, pa11y) | `a11y-ux`; role locators here only as a side effect |
| Visual regression screenshots | `frontend-ui` (`shots`, review) |
| Security test suites (SAST, DAST, trapped diffs) | `security`; abuse cases first are in tdd.md |
| Writing RLS policies, webhook handlers and idempotency stores | `backend-data`; this hub tests them |
| A/B tests and experiments | `product-analytics` |
| Mobile (Detox, Maestro, Flutter integration tests) | `mobile`, with its research |
| LLM evals | `llm-apps` |
