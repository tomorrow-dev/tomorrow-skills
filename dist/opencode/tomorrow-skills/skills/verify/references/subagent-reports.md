# Checking a subagent's report

Read when a subagent, a parallel worker or another session says it finished a task.

Sources: research `docs/research/skills-veille-2026-12.md` section 4.1 ("a subagent's success report
proves nothing until `git diff` or `git status` has been checked", 2026-12), obra/superpowers
`subagent-driven-development` and `verification-before-completion` (verify the agent's work
independently, 2025-12), Anthropic "Best practices for Claude Code" (fresh contexts and verification,
re-read 2026-12), git 2.4x (`git diff`, `git status --porcelain`).

## Why

A report is written by the same process that may have failed. Common failures: nothing was written (the
edit tool errored, the worktree was wrong), files outside the task changed, tests were edited or skipped
to go green, a stub or `TODO` stands in for the work, or the "tests pass" line was never run.

## Method

1. **Before delegating**, record the base: `base=$(git rev-parse HEAD)`. Give the subagent the
   verification command and ask for its raw output, not a summary.
2. **After the report**, run `scripts/diff-after-agent.sh "$base" [allowed paths...]`:
   - exit 0: changes exist and stay in scope; it prints the status and the diffstat;
   - exit 1: nothing changed since the base, whatever the report says;
   - exit 2: files changed outside the allowed paths; they are listed;
   - exit 64: usage error, or not a git repository.
   With worktrees, run it in the subagent's worktree.
3. **Read the diff** against the task: look for deleted or skipped tests, loosened assertions, `.only`,
   commented code, stubs, `TODO`, hard-coded expected values.
4. **Run the checks yourself** on that state. The subagent's run does not count; yours does.
5. **Report** what you saw, not what it said.

## Edge cases

- The subagent committed: the script compares with the base, so commits are included.
- Several subagents share a tree: give each its allowed paths so overlap shows up.
- Generated files (lockfiles, snapshots) changed: allow them explicitly or check why they moved.
