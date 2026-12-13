# Test-driven delivery

Read when building a behaviour, fixing a bug, refactoring, or when a test was written after its code.
This was the `tdd` skill before ADR 0038 folded it into `testing`.

Sources: Kent Beck, *Test-Driven Development: By Example* (2002) and "Canon TDD" (tidyfirst.substack.com,
2023-12); obra/superpowers `test-driven-development` (github.com/obra/superpowers, read 2026-12);
Michael Feathers, *Working Effectively with Legacy Code* (2004, characterization tests); Tomorrow Skills
spec 0001 (red first, regression test, refactor mode, abuse tests).

## Contents

1. Why first
2. The test list
3. The loop in detail
4. By kind of change
5. Commits
6. Red flags

## 1. Why first

A test written after the code tends to check what the code does. A test written first checks what it
should do, and seeing it fail proves it can catch the bug it is there for. That failure is the point:
a test you never saw red proves nothing.

## 2. The test list

Before code, list the behaviours the change needs, one line each, from the acceptance criteria and the
edge cases they imply (empty, one, many, boundary, invalid, unauthorised, concurrent). Pick the one that
teaches the most for the least code. New cases found on the way go on the list, not into the current
step. Done when every acceptance criterion maps to at least one line.

## 3. The loop in detail

1. **Seam.** Test through the public interface the spec names (a function, an endpoint, a command, a
   page), never internals. Code behind a seam can change entirely; its tests should not have to. When
   the seam is not obvious, agree on it before writing the test.
2. **Red.** The smallest test that expresses one line of the list. Run it alone (see `running.md`) and
   read the failure. A failure for another reason (a typo, a missing import, a fixture that throws) is
   not red yet: fix the test until it fails on the assertion that describes the missing behaviour.
3. **Green.** The simplest code that passes. Hard-coding the answer is fine when a second test will
   force the real logic (triangulation); writing the obvious implementation is fine when it is obvious.
   Nothing speculative: the next criterion gets its own test.
4. **Refactor.** With the tests green: names, duplication, structure, in the code and in the tests. No
   behaviour change, so no test expectation changes.
5. **Next line.** Done when every criterion of the ticket has a test you saw fail, then pass, and the
   full suite is green.

One slice at a time. Writing all the tests first, then all the code, tests the shape you imagined rather
than the behaviour you build.

## 4. By kind of change

- **A bug.** No fix without a root cause. Reproduce it with a failing test first, at the lowest level
  that shows it; the test that catches this bug is the one that stops it coming back. If you cannot
  write that test, you do not understand the bug yet: switch to `debug`.
- **Security-relevant code** (auth, permissions, input parsing, payments): write the abuse cases first:
  another user's id, a missing token, an expired one, an oversized or malformed input, a replay.
- **A refactor with no behaviour change.** Pin the current behaviour with characterization tests through
  the seams: call the code, record what it returns (golden files or snapshots are fine for wide
  outputs, reviewed as code), see them pass, then change the structure under them in small green steps
  (`code-quality`).
  Commit as `refactor:`; a changed expectation means the refactor changed behaviour.
- **UI and glue** (pages, wiring, configuration): one integration or end-to-end scenario per criterion;
  unit tests only where logic hides. A new user journey gets its end-to-end test red first.
- **A spike.** Explore freely, then throw it away, or cover it as above before it is merged.
- **A test written after the code** (inherited, or a spike kept): prove it can fail. Break the code on
  purpose (revert the fix, invert the condition, return early), run the test, see red, restore. Or run
  mutation testing on the file (`mutation.md`). Without that, it is a test nobody has seen fail.

## 5. Commits

Red is a step of the loop, not a commit: commit once green, the tests with the code they cover, so every
commit builds (see `commit`). A failing regression test committed alone breaks bisect.

## 6. Red flags

- Production code written before any test ran red.
- A test that passed on its first run, never broken on purpose.
- "I'll add the tests after", "this is just glue", "the types prove it".
- A test changed to match the code after it failed, without asking whether the code was wrong.
- Tests that need a private function exported, or a sleep, to work.

The excuses and their answers: `rationalisations.md`.
