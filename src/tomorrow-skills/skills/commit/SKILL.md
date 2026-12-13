---
name: commit
description: Commit as small Conventional Commits that each build and explain why. Use whenever committing, and before pushing a branch or opening a pull request.
invocation: auto
---

# Commit

History is read far more often than it is written: in a review, in a `git bisect`, by the next person
asking why this line exists. A small commit that explains itself answers them; a large "fix stuff"
commit makes them read the whole diff and guess.

## A good commit

- **One change.** A refactor, a feature and a formatting pass are three commits. If the message needs
  "and", it is probably two.
- **It stands alone.** The project builds and its tests pass at every commit, so a bisect never lands on a
  broken step. Tests go in the same commit as the code they cover: a test committed before its code
  fails the build or the typecheck on its own, which is exactly the broken step a bisect lands on. When a
  repository's history splits them, that is not a reason to keep doing it.
- **Conventional subject:** `<type>(<scope>)?: <what>`, `!` for a breaking change; the hook lists the
  types and refuses anything else. When the harness or the project fixes its own commit rules (trailers,
  one commit per item), follow those.
- **The body says why**: the problem, the reason for this approach, what was ruled out. The diff already
  says what.

## Steps

1. Verify what you are about to commit (`verify`, with the project's declared verification). Done when
   it passes.
2. Stage selectively: review `git diff --staged` and leave out what belongs to another change, debug
   output, and anything generated you did not mean to touch.
3. Commit with a subject and a body. Done when the hooks accepted it.

## Hooks are the floor

**No secret committed.** The hooks refuse a secret, a malformed subject and, unless the project's
policy allows it, a direct push to the default branch. Fix what they report; never `--no-verify`. A real
false positive takes `tomorrow-skills: allow-secret` on its line, where the review will see it.
