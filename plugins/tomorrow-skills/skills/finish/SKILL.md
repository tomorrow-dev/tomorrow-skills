---
name: finish
description: Close a branch of work - verify, then open a pull request, merge, or push as the project allows, and clean up the worktree and the ticket. Use when the work is done, on "pousse", "merge", "fusionne", "on livre", "finish this branch".
disable-model-invocation: true
---

# Finish

The last step is where shortcuts cost the most: an unverified merge breaks the default branch for
everyone, and a forgotten worktree or ticket leaves the next session guessing what is done.

## Under a harness that delivers

When the harness declares its own delivery (merge queue, ticket gate, worktree lifecycle), hand the
branch to it and stop.

## Steps

1. **Verify** (`verify`) on the final state of the branch. Done when it passes after the last commit.
2. **Deliver the way the project does**: the instruction file, `.tomorrow-skills/policy` and the recent
   history say whether it reviews pull requests or pushes straight to the default branch
   (`direct-push=allowed`). Otherwise push the branch and open a pull request whose body says what
   changed, why, and how it was verified. Merge only when the user asked for it, or the project merges
   its own green pull requests.
3. **Clean up**: remove the worktree you created, delete the merged branch, mark the ticket done. Done
   when nothing you started is left dangling.

Say in a line where it landed (pull request link, merged commit) and what remains.
