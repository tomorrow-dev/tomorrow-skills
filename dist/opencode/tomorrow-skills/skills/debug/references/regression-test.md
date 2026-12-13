# Regression test: red then green

Read when writing the test that proves the fix, or when a fix "has no test".

Sources: obra/superpowers `test-driven-development` and `systematic-debugging` phase 4
(github.com/obra/superpowers, read 2026-12); Kent Beck, *Test-Driven Development: By Example* (2002);
Martin Fowler, "The Practical Test Pyramid" (martinfowler.com, read 2026-12).

## Why

A test that was never red may not test the bug at all: wrong input, wrong assertion, mocked away. Seeing
it fail for the bug's reason, then pass with the fix, is the only proof the fix is what changed the
outcome. It also keeps the bug from coming back.

## Method

1. Write the test from the reproduction, at the lowest level that shows the bug (a unit test of the
   origin if possible, an integration test when the bug is in how parts meet). Name it after the
   behaviour: `keeps the customer on archived invoices`, not `fix bug 1234`.
2. Run it **without the fix**. It fails, and the failure message is the bug (the wrong total, the
   thrown error), not a typo, an import error or a missing fixture. Fix the test until it fails for
   the right reason.
3. Apply the fix at the origin. Run the test: green.
4. Run the full suite (`verify`). A fix that breaks something else is not a fix.
5. When the fix was written first anyway: stash it (`git stash push -- <fixed files>`), run the test
   and see it red, `git stash pop`, run it again and see it green. Say you did.

## When a test is not possible

Some bugs cannot be caught by an automated test at a reasonable cost (a race in third-party code, a
hardware fault, a one-off data repair). Then the reproduction script is kept next to the fix or in
the ticket, and the report says plainly that there is no regression test and why. Never imply one.

## Red flags

- "Added a test" and the test passes on the old code.
- The test asserts the new code's structure (a mock was called) rather than the behaviour.
- The test file is committed but skipped, or `.only` left in.
