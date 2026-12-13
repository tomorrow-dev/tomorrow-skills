# Delegation to subagents

Read when tempted to spawn a subagent, when work could run in parallel, or when a subagent reports back.

Sources: obra/superpowers <https://github.com/obra/superpowers> `dispatching-parallel-agents`, `subagent-driven-development`, `executing-plans`,
`using-git-worktrees` (2025-12); Anthropic, Claude Code best practices <https://code.claude.com/docs/en/best-practices> (subagents to keep the main context
clean, 2025-12); research `skills-veille-2026-12.md` §2 and §4.1.

## 1. The four reasons

Delegate only when one holds:

1. **Parallel independent work**: tasks that share no files and no state, each checkable alone.
2. **Isolating a large output**: logs, a wide search, a big diff; the subagent reads it and returns only the
   answer.
3. **Independent review**: a fresh context that did not write the code (code review, security).
4. **Restricting tools**: a read-only explorer, a sandboxed runner.

Anything else (a small task, a coupled change, "to go faster" on sequential work) costs a handoff that loses
context and returns a claim to check. Do it inline.

## 2. The prompt

A subagent saw none of the conversation. Every delegation prompt states:

- **Goal**: the outcome, one sentence.
- **Scope**: the files or directories it may touch, and what is off limits.
- **Constraints**: conventions, commands to run, what not to do (no commit, no push, no new dependency).
- **Return format**: what to send back (a diff summary, a list of findings with `file:line`, the command
  output), short enough to read.

Paste the facts it needs (the task text, the error, the criteria), not the conversation.

## 3. After it reports

A report of success proves nothing until you have seen the change: `git status`, `git diff` against the base,
or `verify`'s `diff-after-agent.sh <base> <paths>`. An empty diff behind "done" means nothing happened. A
change outside its scope is a finding, not a bonus. Then run the project's verification yourself.

## 4. Parallel work

- One worktree per parallel agent (`git worktree add`), so they do not overwrite each other.
- Split by files, not by layers; two agents on the same file will conflict.
- Merge one at a time, verifying after each.
- Keep the count small; the cost of checking grows with each agent.

## 5. Model and cost

Mechanical, repetitive work (cleanup, a checklist of greps, a series of identical edits) suits a cheaper,
faster model where the harness offers a choice. Judgment (conflicts, design, review) keeps the strong one.

## Rationalisations

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "The subagent said all tests pass" | It is a claim | Read the diff, run the checks |
| "Delegating is faster" | Not for coupled or small work | Inline |
| "It has the context" | It has only what you pasted | Write goal, scope, constraints, format |

## Done

Each delegation matches one of the four reasons, its prompt names goal, scope, constraints and return
format, and its result was checked against a diff.
