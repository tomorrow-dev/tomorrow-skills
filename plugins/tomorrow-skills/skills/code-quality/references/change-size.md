# Change size: small pull requests

Read when a pull request or diff is large, before asking for a review, or when planning how to deliver a feature
in reviewable pieces.

Sources: Google Engineering Practices, "Small CLs" <https://google.github.io/eng-practices/review/developer/small-cls.html>
(re-read 2026-12): "100 lines is usually a reasonable size for a CL, and 1000 lines is usually too large";
SmartBear and Cisco, *Best Kept Secrets of Peer Code Review* (Jason Cohen, 2006): review effectiveness drops
beyond 200 to 400 lines of code at a time and past about an hour; research `skills-veille-2026-12.md` §4.4
("small PRs, size checked by script").

## 1. Why small

A small change is reviewed faster and more thoroughly, carries fewer bugs, is easier to merge, roll back and
bisect, and blocks less work when it waits. Reviewers of large changes skim, and the bugs ride through. The
author also loses less when a design objection arrives early on a small change.

"Small" is one self-contained change: one concern, with its tests, leaving the system working. Size is lines, but
also spread: 50 lines across 20 files is harder to review than 200 lines in one.

## 2. Measuring

```sh
scripts/diff-size.sh                 # against origin/HEAD, main or master; limit 400
scripts/diff-size.sh main --max 200
scripts/diff-size.sh main --exclude 'fixtures/*' --exclude '*.generated.ts'
```

It counts added plus deleted lines from the merge-base to the working tree, untracked files included, and leaves
out lock files, snapshots, minified files, source maps and binaries. It prints the five largest files and exits 1
over the limit. The default of 400 follows the review-effectiveness data above; a team that agrees another number
passes `--max`.

## 3. Splitting strategies

| Strategy | When |
|---|---|
| **Structure first** | A refactoring that makes the feature easy goes in its own pull request, merged first (tidy-first.md) |
| **Stacked changes** | Sequential parts (schema, then API, then UI), each reviewed on top of the previous, merged in order |
| **By layer or by file group** | Independent parts touched by one feature; each one still builds and passes |
| **Horizontal then vertical** | Shared plumbing first (types, client, migration with no reader), then one slice of behaviour per change |
| **Behind a flag** | Unfinished behaviour merged dark, enabled when complete; removes the need for a long-lived branch |
| **Parallel change** | A rename or interface change across many callers: expand, migrate in batches, contract (refactoring-catalog.md) |
| **Mechanical apart** | Generated code, a codemod, a formatter pass, a dependency bump: each alone, reviewed as "nothing else changed" |

Every piece keeps the build green and has its tests. A piece that only makes sense with the next one is fine if
the description says so and links it.

## 4. Acceptable large changes

Deleting a whole module, a generated file, a vendored dependency, or a mechanical rename done by a tool. Say so
in the description, separate it from any hand-written change, and give the reviewer the command that produced it
so they can check by re-running rather than reading.

## 5. The description

The first line says what the change does; the body says why, what was ruled out, how it was tested, and what the
reviewer should look at first. Link the ticket and any stacked siblings.

## Red flags

- "It's all related, it has to go together." Usually it can be layered, flagged or stacked.
- A feature, a refactoring and a dependency bump in one pull request.
- A pull request that grew while waiting for review: split off what was added since.

## Checks

- `scripts/diff-size.sh <base>` exits 0, or the description justifies the size (mechanical, deletion): manual.
- Each pull request has one concern: manual, read the commit list.
