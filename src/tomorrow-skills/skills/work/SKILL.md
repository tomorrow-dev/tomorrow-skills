---
name: work
description: How to work on any code task in a repository - read before editing, keep the change to what was asked, plan only when it pays, leave other people's uncommitted changes alone, delegate to subagents for a reason and check what they did, keep the context lean, decide alone or ask, avoid over-engineering, and keep instruction files (AGENTS.md, CLAUDE.md) short; also a look back over a period (rétro, bilan) and a progress report (état, où on en est, status). Use at the start of any task that reads or edits code - a feature, a fix, a refactor, a change asked in a sentence - and when deciding whether to plan, delegate or ask. Not for writing the task list itself (plan), running a written plan (execute), closing a branch (finish), proving a change works (verify), committing (commit), diagnosing a failure (debug), or writing an agent skill (skill-authoring).
invocation: auto
---

# Working on a code task

The cheapest change is the one that does exactly what was asked, in code you read first, without
disturbing anything else. Most agent failures are not wrong code but the wrong amount of it: edits
made blind, scope that grew, a plan nobody needed, someone's work overwritten, a subagent trusted on
its word. This hub is the method around every step; the steps themselves are `plan`, `execute`,
`finish`, and the proof is `verify`.

## 1. Read before editing

Open the files you will change and the one or two that show how this codebase does the same thing
(a sibling module, a test, the instruction file). Search for existing helpers before writing one.
Check `git status`: what is already modified is not yours. Done when you can name the files you
will touch and the convention you will follow. Method and depth: [reading](references/reading.md).

## 2. Keep the scope to what was asked

Touch only the lines the task needs. No drive-by renames, reformatting, dependency bumps or
"while I'm here" fixes: they hide the real change in review and break what nobody asked you to
touch. Note what you saw and say it at the end. Done when every hunk of the diff traces back to
the request. Over-engineering tells and how to cut them:
[anti-overengineering](references/anti-overengineering.md).

## 3. Plan only when it pays

No plan for trivial work, and never a one-step plan. Plan when the work spans several sessions,
introduces a subsystem, migrates data or changes an interface others depend on; then use `plan`,
and `execute` to deliver it. Update a running plan after each subtask. Done when you either
started the edit or have a plan of two or more checkable steps. See [planning](references/planning.md).

## 4. Protect changes that are not yours

Never revert changes you did not make. No `git reset --hard`, `git checkout --`, `git clean`,
`git stash` or force push without the user's consent. A dirty worktree at the start belongs to
someone: work around it, or ask. `scripts/dirty-baseline.sh save` at the start and `check` before
you finish prove you left it intact. See [others' changes](references/others-changes.md).

## 5. Delegate for a reason, then check

Hand work to a subagent in a fresh context for one of four reasons only: independent work that
can run in parallel, isolating a large output (logs, a wide search, a big diff), an independent
review, or restricting tools. Otherwise do it yourself: a handoff loses context. Every prompt
states goal, scope, constraints and return format. A subagent's "done" is a claim: read its diff
(`verify`). See [delegation](references/delegation.md).

## 6. Keep the context lean

Load what you will edit plus one or two references, not the whole tree. Paste raw errors, not
summaries. After two failed corrections of the same thing, stop patching: restart in a fresh
context with a rewritten prompt that says what failed. See [context](references/context.md).

## 7. Decide alone, ask rarely

Decide what is cheap to undo and say the assumption in a line. Stop and ask only for an
irreversible action, a security-sensitive one, a shared side effect (push, merge, publish,
deploy, message) or a plan that no longer holds. Ask everything that blocks you at once, with a
recommended answer first. Keep a rulings log during long autonomous runs. See
[autonomy](references/autonomy.md).

## 8. Instruction files hold what the code cannot say

AGENTS.md, CLAUDE.md and their kin: commands, a code map, traps not derivable from the code.
Short, no capital-letter emphasis, a check to pass rather than an exhortation. They win over this
hub. See [instruction files](references/instruction-files.md).

## Iron laws

- **No fix without a root cause.** Reproduce, explain why it happens, then change the code (`debug`).
- **No "done" without proof.** The checks ran in this session and their output says they pass (`verify`).
- **No secret committed.** Credentials live in the environment or a secret store.

## When the situation is

| Situation | Read |
|---|---|
| Unfamiliar codebase, large repo, unclear convention | [reading](references/reading.md) |
| The diff grew beyond the request, or you want an abstraction | [anti-overengineering](references/anti-overengineering.md) |
| Unsure whether to plan; a plan is running | [planning](references/planning.md) |
| Dirty worktree, someone else's branch, a destructive git command | [others' changes](references/others-changes.md) |
| Tempted to spawn a subagent, parallel work, worktrees | [delegation](references/delegation.md) |
| Long session, repeated failure, huge output | [context](references/context.md) |
| Unsure whether to ask; unattended run | [autonomy](references/autonomy.md) |
| Writing or trimming an instruction file | [instruction files](references/instruction-files.md) |
| A look back over a period; where the project stands | [retro](references/retro.md), [status](references/status.md) |

Done when every line of [checklist.md](checklist.md) holds. Coverage of the research:
[coverage](references/coverage.md).
