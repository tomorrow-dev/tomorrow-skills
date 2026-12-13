---
name: commit
description: Commit as small Conventional Commits that each build, keep structure apart from behaviour, and explain why. Use whenever committing or staging (git commit, git add -p, "commite", "fais un commit"), splitting a mixed diff, rewording commits or squashing fixups before the push, and before pushing a branch or opening a pull request. Not for opening, reviewing or merging the pull request itself, writing a changelog or release notes, or resolving merge conflicts.
invocation: auto
---

# Commit

History is read far more often than it is written: in a review, in a `git bisect`, by the next person
asking why this line exists. A small commit that explains itself answers them; a large "fix stuff"
commit makes them read the whole diff and guess.

## A good commit

- **One change.** A refactor, a feature and a formatting pass are three commits. If the message needs
  "and", it is probably two.
- **Structure apart from behaviour (tidy first).** A rename, an extraction or a move changes no
  behaviour and goes in its own commit, before the change that needs it, with the tests green on both
  sides. A reviewer then reads one commit as "nothing should change" and the other as "this is what
  changes", and a revert takes back one without the other.
- **It stands alone.** The project builds and its tests pass at every commit, so a bisect never lands on a
  broken step. Tests go in the same commit as the code they cover: a test committed before its code
  fails the build on its own. When a repository's history splits them, that is not a reason to keep doing it.
- **Conventional subject:** `<type>(<scope>)?: <what>`, imperative, under about 72 characters, `!` and a
  `BREAKING CHANGE:` footer for a breaking change, with a type from the list the project accepts.
  When the harness or the project fixes its own commit rules (trailers, one commit per item), follow those.
- **The body says why**: the problem, the reason for this approach, what was ruled out. The diff already
  says what.

## Steps

1. Verify what you are about to commit (`verify`, with the project's declared verification). Done when
   it passes.
2. Read the whole diff and sort its hunks: structure, behaviour, unrelated, debug output, generated
   files you did not mean to touch. Done when each hunk belongs to exactly one planned commit, or is
   left out.
3. Stage one commit at a time (`git add -p`, `git diff --staged`), structure first, and commit it with a
   subject and a body. Done when the hooks accepted it.
4. Before pushing several commits, prove each one builds: `scripts/bisect-check.sh <base>` runs
   `.tomorrow-skills/check`, or the command you pass after `<base>`, on every commit of `<base>..HEAD` in a throwaway worktree. Done when it exits 0.

`execute` calls this step after each task, `finish` delivers the branch afterwards; neither replaces it.

## Where to read more

| Situation | Read |
|---|---|
| Choosing a type, scope, `!`, footers, reverts | [conventional](references/conventional.md) |
| A diff mixes refactor and feature, or a hunk mixes both | [tidy-first](references/tidy-first.md) |
| Writing the body, or a reviewer asked "why?" | [messages](references/messages.md) |
| Splitting, squashing, fixups, rewording before a push | [history](references/history.md) |
| Proving every commit builds, a red commit in the range | [bisectable](references/bisectable.md) |
| "Just one big commit", "I'll clean it up later" | [rationalisations](references/rationalisations.md) |

## Hooks are the floor

**No secret committed.** Follow the repository's hooks and commit policy (secret scanning, subject
format, protected branches). Fix what they report; never `--no-verify`. A secret moves out of the
repository (environment, secret store); a real false positive takes the exception marker the project's
scanner documents, on its line, where the review will see it. Harness specifics: `harness/<name>.md`.

Every line of [checklist.md](checklist.md) holds before the branch leaves the machine.
