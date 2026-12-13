# Reading before editing

Read when the codebase is unfamiliar, the repository is large, or the convention for the change is unclear.

Sources: Anthropic, Claude Code best practices <https://code.claude.com/docs/en/best-practices> (explore, then plan, then code; 2025-12, re-read 2026-12);
OpenAI Codex agent prompt `gpt-5.1-codex-max_prompt.md` <https://github.com/openai/codex/blob/main/codex-rs/core/gpt-5.1-codex-max_prompt.md> (search with `rg`, read before editing; 2025-11);
aider usage tips <https://aider.chat/docs/usage/tips.html> (add only the files that need changing; 2025-12); research `skills-veille-2026-12.md` §4.1.

## 1. What to read, in order

1. The instruction file (AGENTS.md, CLAUDE.md, CONTRIBUTING.md): commands, map, traps. It wins over habits.
2. `git status` and `git log --oneline -10`: what is already in flight, how commits look.
3. The files you will change, whole, not a grep hit out of context.
4. One sibling that already does the same kind of thing (a neighbouring route, component, test). Copy its
   shape: naming, error handling, test layout.
5. The tests that cover the area: they say what behaviour is relied on.

Stop there. Reading the whole tree is a context cost with no return (see context.md).

## 2. Search before writing

Before adding a helper, type, constant or dependency, search for it: `rg -n 'formatDate|toIsoDate'`,
`rg -l 'from .*/utils'`, the lockfile for a library that already does it. A second helper that does almost
the same thing is a future bug.

## 3. Worked example

Request: "add a `createdAt` column to the invoices list". Read the list component, the query that feeds it,
the date formatter already used in the orders list, and its test. Then the edit is three hunks that look
like the rest of the code, instead of a new formatter and a new query style.

## Red flags

- Editing a file you have not opened in this session.
- Writing a utility without having searched for one.
- Guessing a command (test, lint) instead of reading it from the instruction file or the manifest.
- "I know how this framework usually does it" when the repository does it differently.

## Done

You can name the files you will touch, the sibling you follow, and the command that will prove the change.
