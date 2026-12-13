# Planning only when it pays

Read when unsure whether a task needs a plan, or while a plan is running.

Sources: research `skills-veille-2026-12.md` §2 (superpowers `writing-plans` granularity only; planning stays
opt-in) and §4.1 (no plan for trivial work, never a one-step plan, update after each subtask); obra/superpowers <https://github.com/obra/superpowers> <https://github.com/obra/superpowers>
`writing-plans`, `executing-plans` (2025-12); Anthropic, Claude Code best practices <https://code.claude.com/docs/en/best-practices> (plan mode for unclear or
multi-file changes, 2025-12); Tomorrow Skills `plan`, `execute`, `finish` (2.0.0).

## 1. When to plan

Plan when at least one holds:

- a new subsystem, or a change to an interface others depend on (API, schema, shared type, CLI flags);
- a data migration, or anything costly to undo;
- the work will not fit one session, or will be split across subagents;
- the user asked for a plan.

Do not plan an ordinary multi-file edit, a bug with a known cause, a rename, a copy change. A plan of one
step is the task itself written twice.

## 2. How it connects

- Writing the tasks (criteria, seams, files, order, tickets): `plan`.
- Delivering them one by one, checked between each: `execute`.
- Closing the branch (verify, pull request, cleanup): `finish`.

This hub does not restate those steps; it decides whether to enter them.

## 3. A plan in the session

For work that needs a few steps but no tickets, keep a short list in the session: each step a verb and a
check ("add the column; migration test passes"). Update it after each subtask: mark done, add what you
learned, drop what is no longer needed. A stale plan misleads the next step.

## 4. When the plan breaks

Something unforeseen (a migration appears, the change doubles, an assumption is false): stop, say what you
found, re-plan. Do not stretch a task to cover it (see autonomy.md, stop cases).

## Red flags

- A plan written for a one-line fix.
- A plan of a single step.
- Steps without a check ("refactor the module").
- Ten steps done and the plan still shows none of them.

## Done

Either the edit started without a plan, or a plan of two or more steps exists, each with a check, and it
reflects the current state.
