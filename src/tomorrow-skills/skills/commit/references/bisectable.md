# Every commit bisectable

Read when proving each commit builds before a push, or when the check fails on one commit in the range.

Sources: Git `git-bisect(1)` and `git-rebase(1)` `--exec` (git-scm.com, read 2026-12); Git `SubmittingPatches`
("make sure each commit builds"); Linux kernel "Submitting patches" ("separate your changes", each patch
must build); Google Engineering Practices, "Small CLs" (read 2026-12).

## Why

`git bisect` halves the range until it finds the first bad commit. A commit that does not build forces a
`git bisect skip`, widens the answer to several commits, and costs the person debugging the time you saved
by not checking. A broken middle commit also breaks a revert or a cherry-pick of its neighbours.

## The check

`scripts/bisect-check.sh <base> [command]` runs `git rebase -x <command> <base>` in a throwaway detached
worktree, so the branch and the working tree are untouched. Pass the project's check command;
without one it falls back to a harness default (harness/tmrw.md) or exits 64. Exit 0 when every commit passes, 1 with the first failing commit named, 64 on a
usage error. `<base>` is where the branch started: `git merge-base HEAD origin/main`.

Choose the command for speed and meaning: the build and the tests that cover the changed code. A full
suite on each of twenty commits may be too slow; the full suite still runs on the tip (`verify`).

## When a commit fails

- A test added before its code: move the test into the code's commit.
- A function used before the commit that adds it: reorder, or merge the two.
- A rename half-applied: finish it in the same commit.
- Fix it with a fixup on the guilty commit (see [history](history.md)), then run the check again.

## Red flags

- "The last commit is green, that is enough." A bisect runs every commit, not the last one.
- A commit named `wip` in the range.
- Generated files (lockfiles, snapshots) committed in a later commit than the change that needs them.

## Checks

- `scripts/bisect-check.sh "$(git merge-base HEAD origin/HEAD)"` exits 0.
