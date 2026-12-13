# Anti-over-engineering and minimal scope

Read when the diff grows beyond the request, when an abstraction looks tempting, or before handing a change
over.

Sources: research `skills-veille-2026-12.md` §4.1 (anti-overengineering list) and §4.4 (extract at the third
occurrence, structure separate from behaviour); Beck, *Tidy First?* (2023); Google engineering practices,
"small CLs" <https://google.github.io/eng-practices/review/developer/small-cls.html> (re-read 2026-12); Anthropic, Claude Code best practices <https://code.claude.com/docs/en/best-practices> (2025-12).

## 1. The list

Deliver exactly what was asked. Without a request, do not add:

- a speculative abstraction (an interface with one implementation, a factory for one product, a plugin
  system nobody asked for): extract at the third occurrence, not the first;
- a configuration file, an option or an environment variable for a value that does not vary;
- a README, a doc page or a comment that restates obvious code;
- tests the task did not call for, beyond what the project's own rules or `testing` require;
- error handling for cases that cannot happen (a type already excludes them, the caller is internal);
- a dependency for a few lines of code;
- backward-compatibility shims for code that has no other caller.

Each costs review time now and maintenance forever, and none was paid for.

## 2. Minimal scope

- Every hunk traces back to the request. `git diff --stat` before handing over: an unexpected file is a
  question to answer.
- No reformatting of untouched lines, no renames on the side, no dependency bumps: they hide the real change.
- A refactor that makes the change easy is fine, but it is its own commit (`commit`), done first.
- What you noticed but did not fix goes into one line of the final message, not into the diff.

## 3. Rationalisations

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "We will need it later" | Later usually needs something else | Write it when the second caller exists |
| "It is only a few lines" | Lines are read many more times than written | Leave it out and mention the idea |
| "It makes it more flexible" | Flexibility nobody uses is complexity | Hard-code, name the constant |
| "While I am here, I fixed the naming" | It buries the change in review | Separate commit, or a note |
| "Defensive code never hurts" | Impossible branches are untested branches | Trust the types and the caller |

## 4. Edge cases

- The user asked for "production-ready": that names a bar (errors handled at the boundary, logs, tests), not
  a licence for abstractions.
- The project's instruction file asks for tests or docs with every change: it wins.
- A real bug next to your change: fix it only if the task cannot be done correctly without it; otherwise
  report it.

## Done

`git diff --stat` shows only files the request needs, and no new file is a config, README or abstraction
nobody asked for.
