# Bisect

Read when a version where it worked is known: "it used to work", a release that broke it, a dependency
upgrade, a test that went red somewhere in the last hundred commits.

Sources: Git `git-bisect(1)` (git-scm.com/docs/git-bisect, Git 2.47, read 2026-12); obra/superpowers
`systematic-debugging` (read 2026-12); Zeller, *Why Programs Fail* (2009), delta debugging.

## Why

A binary search finds the first bad commit among 1000 in about 10 runs, without reading any of them.
Reading the history finds what looks suspicious, which is rarely what broke. The first bad commit's
diff then shows the cause in a few lines.

## The script

`scripts/bisect-run.sh [--here] <good> [<bad>] -- <command>` runs `git bisect run` for you:

- it checks first that the command passes on `<good>` and fails on `<bad>` (exit 2 otherwise): an
  oracle that does not separate them gives a confident wrong answer;
- it bisects in a throwaway worktree, so your branch and working tree are untouched; `--here` bisects
  the current worktree (no tracked changes allowed) when the command needs untracked files such as
  `node_modules` or a build cache, and returns to your branch afterwards;
- exit 0 names the first bad commit with its stat, 1 when only skipped commits remain, 64 on misuse.

`<bad>` defaults to `HEAD`. `<good>` is a tag, a release commit or `git log --before=...`'s last commit.

## Writing the oracle

The command answers one question about one commit: 0 good, 1 to 127 bad, **125 skip** (this commit
cannot be tested: it does not build, a dependency is missing). Above 127 aborts the bisect.

- Narrow: the one test that shows the bug, not the whole suite, so an unrelated red commit does not
  mislead the search. `npm test -- totals.test.ts`, `cargo test totals`, `pytest tests/test_totals.py`.
- Build what it needs: `npm ci --silent && npx vitest run totals || exit 1`; turn a build failure into
  a skip: `make || exit 125; ./run-check`.
- A test written today does not exist in old commits: keep it outside the repository (in `/tmp` or the
  scratchpad) and copy it in, or write the check as a script that calls the public interface.
- Deterministic: a flaky oracle sends the search the wrong way. Repeat it inside the oracle
  (`for i in 1 2 3; do cmd || exit 1; done`) if it flakes.

## Variations

- **Not a bug but a change**, such as "when did it get faster": `git bisect start --term-old=slow
  --term-new=fast` (the script uses good and bad; run git directly for custom terms).
- **Merges in the range**: `git bisect start --first-parent` finds the merge that brought it in, then
  bisect inside that branch.
- **Only some paths matter**: `git bisect start <bad> <good> -- src/billing` limits the candidates.
- **A dependency, not your code**: bisect the dependency's versions by hand (halve the version range in
  the lockfile), or bisect its own repository with the same oracle.
- **Configuration or data**: halve the config keys, the feature flags or the input file the same way.

## After the first bad commit

Read its diff with the failing case in mind; the cause is in it or in an assumption it broke. Confirm
it: revert that commit on top of `HEAD` in a scratch branch and see the bug go. Then trace to the exact
line ([root-cause tracing](root-cause-tracing.md)) and fix forward with a regression test; reverting is
a mitigation, not the fix, unless the commit was wrong as a whole.

A history where every commit builds keeps bisect cheap: see the `commit` hub (`bisect-check.sh`).

## Red flags

- Reading `git log` for an hour when a good tag exists.
- An oracle never run on the good commit.
- "Bisect said commit X" with every candidate skipped.
