## In Tomorrow Code

- **Guard hook.** `bin/lib/guard.sh` refuses a commit with a secret, a subject that is not a
  Conventional Commit, and a direct push to the default branch unless `.tomorrow-skills/policy` sets
  `direct-push = allowed`.
- **Accepted types.** The hook's `COMMIT_TYPES`; use it as `TYPES` in the checklist's subject grep.
  Scopes accept `[A-Za-z0-9._/-]+`; `Merge`, `Revert `, `fixup!`, `squash!` and `amend!` subjects pass.
- **Secret false positive.** Put `tomorrow-skills: allow-secret` on the line, where the review sees it.
- **Check command.** `.tomorrow-skills/check` is the project check; `scripts/bisect-check.sh <base>` runs
  it on every commit when no command is given.
