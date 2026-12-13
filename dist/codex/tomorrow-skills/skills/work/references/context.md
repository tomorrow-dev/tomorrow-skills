# Context hygiene

Read in long sessions, after repeated failures, or when a command produces a huge output.

Sources: Anthropic, Claude Code best practices <https://code.claude.com/docs/en/best-practices> (clear between tasks, course-correct early, after two failed
corrections start fresh; 2025-12, re-read 2026-12); aider usage tips <https://aider.chat/docs/usage/tips.html> (add only files that need editing, paste
raw errors; 2025-12); research `skills-veille-2026-12.md` §4.1.

## 1. Load little

Load the files you will edit and one or two references. Use search (`rg -n`, `git grep`) to find the
relevant lines instead of reading whole directories. Every token loaded competes with the instructions.

## 2. Raw over paraphrase

Paste the exact error, stack trace and command, not a summary. A paraphrase drops the line that mattered.
Trim to the relevant part (`| tail -50`, the first failure), but do not rewrite it.

## 3. Large output

Logs, full test runs, wide searches and big diffs: filter them (`grep`, `--stat`, `| head`) or hand them to a
subagent that returns only the answer (delegation.md, reason 2).

## 4. Two failed corrections

If the same thing failed twice after correction, the context is now full of wrong attempts that steer the
next one. Stop. Start a fresh session (or subagent) with a rewritten prompt: the goal, what was tried, why it
failed, the constraint you missed. This is cheaper than a third patch.

## 5. Between tasks

Unrelated tasks get a fresh context. Before switching or compacting, keep the state that matters: changes
made, errors met, decisions taken, what is next. Drop tool output already reflected in the code.

## Red flags

- Reading a directory listing then every file in it.
- "The error says something about types" instead of the error.
- A third attempt at the same fix in the same context.

## Done

The context holds the files being edited, the relevant references and raw errors, and no correction was
attempted a third time in the same context.
