## In Tomorrow Code

When Tomorrow Code's router injects this core, the steps still apply; its planner, workflows and ticket
runner own planning, isolation and scheduling (`plan`, `execute`). A question goes to the ticket and never
blocks the session. Workers run in their own worktrees: check each worker's result with
the `verify` skill's `scripts/diff-after-agent.sh` before marking the ticket done, and run `scripts/dirty-baseline.sh save`
in a shared worktree before editing.
