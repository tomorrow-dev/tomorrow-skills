# Conventional Commits: the subject line a program reads

Read when choosing a type or scope, marking a breaking change, writing footers or a revert.

Sources: Conventional Commits 1.0.0 (conventionalcommits.org, read 2026-12); commitlint
config-conventional 19.x type list (2026-12); Git `git-revert(1)` and `git-interpret-trailers(1)`
(git-scm.com, read 2026-12); Chris Beams, "How to Write a Git Commit Message" (2014, still the reference for the
subject line).

## Grammar

```
<type>[(<scope>)][!]: <description>

[body]

[footer(s)]
```

- **type** — what kind of change, from the list the project accepts. The common set is
  `feat fix docs refactor test chore ci build perf style revert`; the project's commitlint config or hook is authoritative.
  - `feat` adds behaviour a user can see (minor bump); `fix` corrects behaviour (patch bump).
  - `refactor` changes structure, never behaviour. If a test had to change its expected value, it is not
    a refactor.
  - `perf` is a behaviour-preserving speed-up; `style` is formatting only; `test` adds or fixes tests with no
    production change; `build`/`ci` touch the build or the pipeline; `chore` is the rest (dependencies,
    tooling); `docs` is documentation only.
- **scope** — optional, a noun the project already uses (a package, a module): `fix(parser): ...`. Do not
  invent a new scope per commit; read `git log --format=%s -50` for the ones in use.
- **description** — imperative, lower case after the colon, no trailing period, under about 72 characters
  for the whole line ("add", not "added" or "adds"). It completes "If applied, this commit will ...".
- **breaking change** — `!` before the colon, and a `BREAKING CHANGE: <what breaks and how to migrate>`
  footer. A release tool reads both to bump the major version.
- **footers** — `Token: value` trailers after a blank line: `Refs: #123`, `Closes: #45`, `Co-authored-by:`.
  Follow the harness or project for which trailers it requires or forbids; never add one it did not ask for.

## Choosing when two fit

| Change | Type |
|---|---|
| Rename a function, no behaviour change | `refactor` |
| Fix a bug and rename around it | two commits: `refactor`, then `fix` |
| Upgrade a dependency to get a fix | `fix` if users see the fix, otherwise `chore(deps)` / `build` |
| Add a test for existing behaviour | `test` |
| Add a feature behind a flag that is off | `feat` |
| Reformat a file | `style`, alone |

## Reverts

`git revert <sha>` writes `Revert "<subject>"` and `This reverts commit <sha>.` Keep that line, prefix the
subject with `revert:` when the hook requires a type, and say in the body why the change is taken back.

## Checks

- `git log --format=%s <base>..HEAD | grep -vE '^(feat|fix|docs|refactor|test|chore|ci|build|perf|style|revert)(\([a-z0-9-]+\))?!?: .{1,72}$'`
  prints nothing.
- Where the project has commitlint: `npx commitlint --from <base>` exits 0.
