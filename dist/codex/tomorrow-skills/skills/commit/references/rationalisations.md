# Rationalisations and red flags

Read when tempted to skip a split, a body or a check, or when someone asks for "just one commit".

Sources: obra/superpowers rationalisation tables (github.com/obra/superpowers, read 2026-12); Kent Beck,
*Tidy First?* (2023); Google Engineering Practices, "Small CLs" (read 2026-12).

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "It is one logical change, the rename was needed for it." | The rename changes no behaviour; mixed in, it hides the line that does. | Commit the rename first, then the change. |
| "Splitting takes too long." | `git add -p` takes a minute; a reviewer untangling the mix takes longer, every time. | Split by hunk; stash and redo if interleaved. |
| "The PR will be squashed anyway." | The review reads the commits, and the squash message still needs the why. | Split for the review; write the PR title as a Conventional subject. |
| "The diff explains itself." | It explains what, not why or what was ruled out. | Write the body. |
| "The last commit passes, so the branch is fine." | Bisect lands on the middle ones. | `scripts/bisect-check.sh <base>`. |
| "The hook is wrong, `--no-verify` this once." | The hook is the floor; bypassing it is how secrets ship. | Fix what it reports, or mark a real false positive on its line. |
| "The user said commit everything quickly." | Speed is a reason to commit now, not to commit badly; the split is minutes. | Make the small commits now, and say so in a line. |
| "I'll clean up history before merge." | Later rarely comes, and fixups pile up on top of red commits. | Shape before the push. |

## Red flags in the output

- One commit whose subject needs "and", or touches unrelated directories.
- `refactor:` with a changed test expectation.
- No body on a `feat` or `fix`.
- `wip`, `fixup!` or `tmp` subjects left before a push.
