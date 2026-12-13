# Protecting changes that are not yours

Read when the worktree is dirty at the start, when working on a shared or someone else's branch, or before
any git command that discards or rewrites.

Sources: OpenAI Codex agent prompt `gpt-5.1-codex-max_prompt.md` <https://github.com/openai/codex/blob/main/codex-rs/core/gpt-5.1-codex-max_prompt.md> (never revert changes you did not make; no
`git reset --hard` or `git checkout --` unless asked; 2025-11); research `skills-veille-2026-12.md` §4.1;
obra/superpowers `using-git-worktrees` (2025-12); git 2.47 documentation <https://git-scm.com/docs/git-worktree>, <https://git-scm.com/docs/git-stash>, <https://git-scm.com/docs/git-restore> for `worktree`, `stash`, `restore`
(re-read 2026-12).

## 1. The rule

Never revert changes you did not make. Uncommitted edits, untracked files and local branches may be the
user's or another agent's unsaved work, and git cannot bring them back once discarded.

Commands that need the user's consent first: `git reset --hard`, `git checkout -- <path>`, `git restore`
on files you did not edit, `git clean -fd`, `git stash` (and `stash drop`), `git push --force`, `git branch -D`,
`rm` on untracked files you did not create, `git rebase` of a shared branch.

## 2. A dirty worktree at the start

1. `scripts/dirty-baseline.sh save` records every modified and untracked file with its content hash.
2. Leave those files alone. If your task needs one of them, edit around the existing change and say so; if
   their changes conflict with the task, ask.
3. Unrelated changes appear while you work (another agent, the user): ignore them, never "clean them up".
4. Before finishing: `scripts/dirty-baseline.sh check` exits 0 when every file recorded is unchanged, and 2
   naming any you altered or removed. A file you edited on purpose is listed; say so in your report.
5. Commit only your own hunks (`git add -p`, `commit`).

## 3. Isolation for parallel work

When several agents or a subagent work at once, give each its own worktree
(`git worktree add ../<repo>-<task> -b <branch>`) rather than sharing one checkout. Remove it when done
(`finish`). See delegation.md.

## 4. Edge cases

- A lockfile or generated file changes as a side effect of your build: it is yours if your change caused it;
  otherwise restore nothing, mention it.
- The user says "clean up": confirm what that covers before discarding anything you did not create.
- A merge conflict with someone's commit: resolve preserving both intents, never by taking "ours" wholesale.

## Done

`scripts/dirty-baseline.sh check` exits 0 (or each listed file is one you meant to edit and say so), and no
discarding command ran without consent.
