# Tidy first: structure and behaviour in separate commits

Read when a diff mixes a refactor and a feature or fix, or when one hunk holds both.

Sources: Kent Beck, *Tidy First?* (O'Reilly, 2023), chapters on separating tidying from behaviour
changes; Martin Fowler, *Refactoring* 2nd ed. and refactoring.com/catalog (read 2026-12); Google
Engineering Practices, "Small CLs" (google.github.io/eng-practices, read 2026-12).

## Why

A structure change (rename, extract function, move file, inline, reorder) keeps every output the same.
A behaviour change alters one. Mixed in one commit, the reviewer cannot tell which line is meant to change
the result, a bisect lands on a commit too big to read, and a revert of the bug also reverts the rename the
rest of the code now depends on.

## Method

1. List the hunks (`git diff`, or `git add -p` and answer `?`). Label each: **S** structure, **B**
   behaviour, **X** unrelated.
2. Order: S commits first, then B, each X in its own commit or left unstaged. Tidy first, because the
   feature reads simpler on top of the tidied code and the tidying is cheap to review on its own.
3. A hunk with both: split it with `git add -p` then `s`, or `e` to edit the hunk. When the lines are
   interleaved, stash the work (`git stash`), redo the structure change alone (an editor rename or move is
   fast), commit it, then `git stash pop` and resolve: what remains is the behaviour change.
4. Run the tests on each commit. The S commit passes with the old tests unchanged; if a test expectation had
   to change, that hunk was behaviour.
5. Name the catalogue refactoring in the S subject: `refactor(cart): extract computeTotal`,
   `refactor: rename userId to accountId`, `refactor: move auth helpers to lib/auth`.

## Worked example

A diff renames `getUser` to `findUser` across ten files and adds a cache to `findUser`.

- `refactor(users): rename getUser to findUser` — ten files, tests untouched and green.
- `feat(users): cache findUser results for 60 s` — one file and its test; the body says why 60 seconds.

## Red flags

- A `refactor:` commit changes a test's expected value.
- A `feat:` commit touches thirty files when the behaviour lives in two.
- "I'll split it if the reviewer asks." The reviewer already pays for the mix when reading it.
- A formatter ran over the whole file in the same commit as a fix. Format first, alone (`style:`).

## Checks

- `git show --stat <sha>` of each `refactor:` commit touches no test expectation: manual, read the test diff.
- The S commit passes the check alone: `scripts/bisect-check.sh <base>` exits 0.
