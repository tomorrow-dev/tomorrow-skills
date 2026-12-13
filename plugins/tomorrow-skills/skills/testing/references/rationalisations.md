# Rationalisations and red flags

Read when tempted to skip a test, skip the red step, retry a flaky test, or mock your way to green, or
when someone asks for code "without tests, quickly".

Sources: obra/superpowers `test-driven-development` rationalisation table (github.com/obra/superpowers,
read 2026-12); Kent Beck, "Canon TDD" (2023-12); Google Testing Blog on flaky tests (2016-05).

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "It is too simple to test." | Simple code is where the off-by-one, the null and the wrong sign live, and the test takes a minute. | Write the test first; it is one line of the list. |
| "I'm in a hurry, skip the tests." | The test is the fastest proof the code works; without it you verify by hand, every time, later. | Write the smallest red test now and say in a line that it was kept short. |
| "I'll add tests after." | Tests written after check what the code does, not what it should do, and "after" rarely comes. | Red first. If code already exists, break it on purpose to see the test fail. |
| "It passed the first time, so it works." | A test never seen red may not run or may assert nothing. | Revert or break the code, see red, restore. |
| "The types prove it." | Types check shapes, not values, boundaries or behaviour. | Test the behaviour; keep the types too. |
| "Mocking everything makes it a unit test." | Mocking your own modules tests the mocks; the real wiring stays untested. | Real collaborators you own, fakes only at boundaries you do not own. |
| "Add retries, CI must be green." | Retries hide a bug and teach the team to ignore red. | Reproduce with `--repeat-each`, fix the cause, or quarantine with a ticket. |
| "Just skip it for now." | A skip without a ticket is a silent deletion. | Quarantine with a reason that names the ticket and an owner. |
| "We have 100% coverage, the tests are fine." | Coverage counts lines run, not results checked. | Run mutation testing on the critical files. |
| "The failure was already there." | A claim until shown on the base commit. | Run it on the base in a throwaway worktree, or say it is unverified. |
| "I'll just update the snapshot." | `-u` accepts whatever changed, including the bug. | Read the diff of the snapshot; update only what the change intended. |
| "The test is wrong, I'll change the expected value." | Maybe; or the code is. | Re-read the criterion; change the expectation only if the spec says so, and say so. |

## Red flags in the output

- Code in the diff with no test in the diff, for a behaviour change or a bug fix.
- "Tests pass" with no command and no summary line quoted, or a run older than the last edit.
- `retries` raised, `.skip`, `.only`, `waitForTimeout` or a longer timeout added in the same change as a
  "fix" for a failing test.
- `vi.mock`/`jest.mock` of a relative path in a new test.
- A test whose expected value is computed with the code's own formula.
