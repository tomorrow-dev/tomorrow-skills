# Running tests and reading the result

Read when you need the command for one test or for the whole suite, or a run's output is ambiguous.

Sources: Vitest CLI docs (vitest.dev/guide/cli, Vitest 3, read 2026-12); Jest CLI docs (jestjs.io, Jest
30); Playwright CLI (playwright.dev/docs/test-cli, 1.5x, read 2026-12); pytest docs (docs.pytest.org,
pytest 8); The Cargo Book, `cargo test` and cargo-nextest docs (nexte.st, read 2026-12); Anthropic
"Best practices for Claude Code" (give the agent a way to verify, re-read 2026-12).

## Find the runner

`scripts/detect-test-runner.sh [dir]` prints one line per runner it finds: name, the full-suite command,
the one-file command (with `<file>` to fill). It reads lockfiles to pick `pnpm exec`, `yarn`, `bunx` or
`npx`. When the project's instruction file (`AGENTS.md`, `CLAUDE.md`) or `.tomorrow-skills/check` names a
command, that one wins: the script is a fallback.

If the instruction file does not say how to run one test file, add the line: the next session should not
have to rediscover it.

## One test, then the suite

| Runner | One file | One test by name | Full suite, non-interactive |
|---|---|---|---|
| Vitest | `vitest run path/to/x.test.ts` | `vitest run -t "rejects expired"` | `vitest run` |
| Jest | `jest path/to/x.test.ts` | `jest -t "rejects expired"` | `jest --ci` |
| Playwright | `playwright test e2e/checkout.spec.ts` | `playwright test -g "pays"` | `playwright test` |
| pytest | `pytest tests/test_x.py` | `pytest -k rejects_expired` | `pytest -q` |
| cargo | `cargo test --test api` | `cargo test rejects_expired` | `cargo test --all-targets` (or `cargo nextest run`) |
| Go | `go test ./pkg/x` | `go test ./pkg/x -run TestRejects` | `go test ./...` |
| pgTAP (Supabase) | `supabase test db` (runs all of `supabase/tests/`) | one file per concern | `supabase test db` |

Vitest without `run` starts watch mode and never exits; always pass `run` (or `--run`) in an agent
session or CI.

The loop runs the one test (fast feedback); "done" needs the full suite, because your change can break
a test you never opened.

## Reading the result

- Exit code first, then the summary line: passed, failed, **skipped, todo, pending, flaky**. A green run
  with 40 skipped tests is not the suite.
- "No tests found" or "0 tests" exits 0 with some runners or filters: a filter typo proves nothing.
- Read the first failure, not the last line; later failures often cascade from it.
- Name every failure in the report, including ones you believe were already failing. "Pre-existing" is a
  claim: show it fails on the base commit in a throwaway worktree (`git worktree add --detach /tmp/base <base>`),
  or say it is unverified. Never stash or reset someone else's uncommitted work to check.
- Warnings about act(), unhandled rejections or open handles are bugs in the tests; they become flaky
  failures later.
