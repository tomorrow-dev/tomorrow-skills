# Test smells

Read when reviewing tests (yours or someone else's), when `scripts/lint-test-smells.sh` reports a
finding, or when a test is hard to understand or keeps breaking on refactors.

Sources: Gerard Meszaros, *xUnit Test Patterns* (2007, smell catalogue); Kent Beck, "Test Desiderata"
(2019); Google Testing Blog, "Testing on the Toilet" series (read 2026-12); Playwright best practices
(re-read 2026-12); Vitest and Jest docs on mocking (read 2026-12).

## What the lint checks

`scripts/lint-test-smells.sh [files...]` reads the given test files, or every tracked test file, and
prints `file:line: rule: line`. Exit 0 clean, 1 on any finding, 64 on a usage error. A line that is a
deliberate exception takes the marker `test-smell: allow` with the reason, where the review sees it.

| Rule | Matches | Why it is a smell |
|---|---|---|
| `focused` | `it.only`, `test.only`, `describe.only`, `fit(`, `fdescribe(` | Every other test silently stops running |
| `skip-no-reason` | `.skip(`, `xit(`, `xdescribe(`, `test.fixme(`, `#[ignore]`, `@pytest.mark.skip` with no ticket reference (`#123`, a URL, or `reason=`) on the line | A skip without a ticket is a deletion nobody reviewed |
| `hard-wait` | `waitForTimeout(`, `sleep(` / `setTimeout(` awaited in a test, `time.sleep(`, `thread::sleep(` | Too short on a slow machine, too long on a fast one: flaky and slow |
| `non-retrying-assert` | `expect(await x.isVisible())` and the like (`isHidden`, `isEnabled`, `isChecked`, `textContent`, `innerText`, `getAttribute`, `inputValue`, `count`) | Checks once instead of waiting: flaky (`e2e-playwright.md` §3) |
| `own-module-mock` | `vi.mock('./…')`, `jest.mock('../…')`, `vi.mock('@/…')`, `vi.mock('~/…')` | Mocks code you own: the test tests the mock (`levels.md` §3) |
| `tautology` | `expect(true).toBe(true)`, `assert True`, `assert!(true)`, `assert 1 == 1` | Asserts nothing |

## Smells the lint cannot see

Check these by reading:

- **Implementation coupling:** asserts on private state, call counts of internal collaborators, or the
  SQL a repository emits. Breaks on refactors that keep behaviour.
- **Tautological expectation:** recomputes the expected value with the same logic as the code
  (`expect(total(items)).toBe(items.reduce((s, i) => s + i.price, 0))`). Write `42` out.
- **No assertion, or only "does not throw".** Coverage goes up, nothing is checked.
- **Mystery guest:** the test depends on a fixture file or seed row it does not show. Build the data in
  the test, or name the fixture so the reader sees what matters.
- **Eager test:** one test checks ten behaviours; the first failure hides the rest and the name lies.
- **Conditional logic in tests:** `if`/loops deciding what to assert. Split into cases or a table
  (`it.each`, `@pytest.mark.parametrize`, `rstest`).
- **Snapshot as a dumping ground:** a 500-line snapshot nobody reads gets updated blindly with `-u`.
  Snapshot small, stable, reviewed outputs only; prefer explicit assertions.
- **Shared mutable fixtures** across tests (`beforeAll` that creates data tests modify).
- **Test name that describes the code** (`test_calculate`) instead of the behaviour
  (`rejects an expired coupon`).
- **Assertion roulette:** many unlabeled asserts, so a failure does not say which promise broke.
- **Testing the framework:** asserting that React renders a prop or that the ORM saves a row.
