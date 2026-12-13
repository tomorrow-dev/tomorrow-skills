---
name: execute
description: Deliver a plan task by task - inline, or one fresh subagent per task with a check between each - test-first, verified, committed. Use on "implémente", "exécute le plan", "go", "enchaîne", when delivering a ticket or a planned task.
disable-model-invocation: true
---

# Execute

A plan delivered in one long run drifts: context fills, early choices are forgotten, and a mistake in
task two surfaces in task six. Small tasks, each finished and checked before the next, keep every step
cheap to correct.

## Under a harness that runs work

When the harness declares workflows, parallel workspaces or a ticket runner, hand the tasks to it: it
owns isolation, scheduling and merging. Its ticket sheet and the project's rules win over these steps.

## Steps

1. Take the next unblocked task. Restate its criteria in a line. Done when you can name its first test.
2. Deliver it with `testing` (`debug` when something fails for a reason you cannot explain).
   - **Inline** for small or tightly coupled tasks.
   - **One fresh subagent per task** when tasks are independent or context is heavy: give it the task
     text, the files, the criteria and the verification command, not the conversation. Independent tasks
     can run in parallel in separate worktrees.
3. Check the result yourself: read the diff against the criteria, and run the project's verification
   (`verify`). A subagent's "done" is a claim, not proof. Done when the evidence is in front of you.
4. Commit it (`commit`) and mark the task done where it is tracked.
5. Something the plan did not foresee (a migration, a new interface, twice the size): stop, say what you
   found, and re-plan rather than stretch the task.

Done when every task is committed and verified. Next: `code-quality` (review), then `finish`.
