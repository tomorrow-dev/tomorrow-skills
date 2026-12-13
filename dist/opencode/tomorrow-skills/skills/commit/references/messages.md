# Messages that say why

Read when writing a commit body, or when a reviewer or future reader asked "why is this here?".

Sources: Chris Beams, "How to Write a Git Commit Message" (cbea.ms, 2014, read 2026-12); Git
`SubmittingPatches` (git-scm.com, git-scm.com, read 2026-12), "describe your changes"; Linux kernel
"Submitting patches" (docs.kernel.org, 2026-12), "Describe your changes"; Google Engineering Practices,
"Writing good CL descriptions" (read 2026-12).

## What the body holds

The diff shows what changed. The body holds what the diff cannot:

- **The problem**: what was wrong or missing, observed how (an error, a ticket, a measurement).
- **Why this approach**: the constraint that decided it.
- **What was ruled out**, and why, when a reader would otherwise suggest it.
- **Consequences**: a migration to run, a behaviour that changes for users, a follow-up left on purpose.

Wrap at about 72 columns. A blank line after the subject. Reference the ticket in a footer, but the body
must stand without it: trackers move, history stays.

## Examples

Weak:

```
fix: fix bug in login
```

Good:

```
fix(auth): refresh the session before it expires, not after

Users on slow networks were logged out mid-form: the refresh fired on the
first 401, and the retried POST lost its body. Refreshing at 80 % of the
token lifetime avoids the 401 entirely. A retry queue was ruled out: it
would replay non-idempotent requests.

Refs: #812
```

A trivial change may have no body (`style: format config.ts`). A behaviour change always has one.

## Red flags

- The subject says "fix stuff", "wip", "update", "changes", "misc".
- The body paraphrases the diff line by line ("changed x to y in file z").
- The why is in the pull request description only: squash-merges and later readers lose it.
- An agent's own process narrated ("I ran the tests and then...") instead of the reason for the change.

## Checks

- `git log --format='%h %s' <base>..HEAD | grep -iE ': (wip|fix|update|changes|misc|stuff)$'` prints nothing.
- Every `feat` and `fix` commit has a body: `git log --format='%h %s%n%b---' <base>..HEAD` and read it (manual).
