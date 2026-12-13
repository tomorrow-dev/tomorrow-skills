# Shaping history before a push

Read when splitting a commit, squashing fixups, rewording, or reordering before a branch is pushed.

Sources: Git documentation for `git-rebase(1)` (`--autosquash`, `--exec`, `--update-refs`), `git-commit(1)`
(`--fixup`, `--fixup=amend:`), `git-add(1)` (`--patch`), `git-absorb` 0.6 (2026-12); git-scm.com docs (read 2026-12).

## Rules

- **Rewrite only what you have not shared.** Before the push, shape freely. After others fetched the
  branch, add commits instead, unless the project rebases reviewed branches (then `--force-with-lease`,
  never `--force`).
- **Never discard work you did not write**: no `reset --hard` or `checkout --` over another person's or
  agent's changes without consent.
- **Interactive commands do not work in every agent shell.** Prefer the non-interactive forms below.

## Recipes (non-interactive)

| Goal | Command |
|---|---|
| Stage part of a file | `git add -p <file>` (or write a patch and `git apply --cached`) |
| Fix an earlier commit | `git commit --fixup=<sha>`, then `GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash <base>` |
| Reword an earlier commit | `git commit --fixup=reword:<sha>`, then the autosquash rebase |
| Undo the last commit, keep the changes | `git reset --soft HEAD~1` |
| Split the last commit | `git reset HEAD~1`, then stage and commit in parts |
| Run the check on each commit | `scripts/bisect-check.sh <base>` |

`GIT_SEQUENCE_EDITOR=:` accepts the generated todo list as is, so an autosquash rebase runs without an editor.

## Squash or keep?

Keep commits that each tell one step a reviewer or bisect needs (tidy, then feature). Squash commits that
only fix the previous one ("fix typo", "address review", "oops"): they are noise in a bisect and often
red on their own. When the project squash-merges pull requests, the pull request title becomes the
Conventional subject; the individual commits still need to build for the review.

## Checks

- No `fixup!`, `squash!` or `amend!` left: `git log --format=%s <base>..HEAD | grep -E '^(fixup|squash|amend)!'` prints nothing.
