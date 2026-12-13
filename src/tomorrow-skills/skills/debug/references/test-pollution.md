# Test pollution

Read when a test passes alone and fails with the others, depends on the order, or when a stray file,
database row or global setting appears after the suite runs.

Sources: obra/superpowers `systematic-debugging` and its `find-polluter.sh` (github.com/obra/superpowers,
read 2026-12); Google Testing Blog, "Flaky Tests at Google and How We Mitigate Them" (2016, read
2026-12); pytest-randomly and Jest `--randomize` documentation (read 2026-12).

## Why

An order-dependent failure is not flaky: it is deterministic once the order is fixed. One earlier test
leaves state behind (a file, a row, a mock not restored, an environment variable, a module-level cache,
a fake timer, a changed working directory) and the victim reads it. Finding the polluter by hand among
hundreds of files takes hours; a script takes one run per file.

## The script

`scripts/find-polluter.sh --run '<command with {}>' (--check '<victim>' | --creates <path>) <candidates...>`
runs each candidate alone, in order, then the check, and names the first candidate after which the
check fails. Exit 0 polluter named, 1 none found, 2 the check already fails before any candidate runs
(a plain failure, not pollution), 64 misuse.

- **A stray artifact**: `--creates .git` or `--creates tmp/uploads`, with
  `--run 'npx vitest run {}'` and the candidates from `git ls-files '*.test.ts'`.
- **State outside the process** (a database, files): `--check 'npx vitest run tests/cart.test.ts'`.
- **State inside the process** (globals, module caches, mocks): run each candidate before the victim in
  one process and let the run's exit code decide:
  `--run 'npx jest --runInBand {} tests/cart.test.ts'` (no `--check`), or `pytest -p no:randomly {} tests/test_cart.py`.

Candidates are the tests that run before the victim in the failing order; the runner's verbose or
`--listTests` output gives that order. For thousands of files, halve the list by hand first (run the
first half then the victim), then let the script finish.

## Fix

The polluter is the bug, not the victim. Make it clean up after itself (`afterEach` restoring mocks,
timers, env and cwd; transactions rolled back; temp dirs from `mkdtemp`), or make the shared resource
per-test. Then run the suite in random order a few times (`vitest --sequence.shuffle`, `jest
--randomize`, `pytest` with pytest-randomly installed, `cargo test` already runs in parallel) to flush out the next one.
Keep the script's run as evidence: after the fix it exits 1.

## Red flags

- Marking the victim `.skip` or reordering the files.
- `--runInBand` or `--no-parallel` added as "the fix".
- A `beforeEach` in the victim that resets what the polluter changed: it hides the polluter from every
  other test.
