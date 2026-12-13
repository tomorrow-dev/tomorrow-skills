# Hotspots and the debt ratchet

Read when asked where to refactor first, when prioritising technical debt, or when a debt metric (lint warnings,
`any`, `unwrap`, skipped tests) is too large to fix at once.

Sources: Adam Tornhill, *Your Code as a Crime Scene* 2nd ed. (Pragmatic, 2024) and *Software Design X-Rays*
(2018): hotspots as change frequency times complexity; Michael Feathers, "Getting Empirical about Refactoring"
(2011) on churn versus complexity; Sandi Metz, "The Wrong Abstraction" (2016, sandimetz.com); research `skills-veille-2026-12.md` §4.4 ("refactor hotspots (churn × size);
ratchet debt metrics"); the `tomorrow-skills hotspots` and `ratchet` commands (`bin/lib/legacy.sh`, 2026-12).

## 1. Why hotspots

Most code is rarely touched; a small share of files takes most of the changes, and in those files complexity costs
every week. A complex file nobody changes is cheap debt; a simple file that changes daily is fine. The overlap,
frequent change on large or complex code, is where a refactoring pays back first, and where bugs cluster.

## 2. Finding them

```sh
tomorrow-skills hotspots                     # last 12 months, top 15: changes, lines, file
tomorrow-skills hotspots --since "6 months ago" -n 30
```

Without the CLI, the same list in plain git:

```sh
git log --since="12 months ago" --no-merges --name-only --format= | grep -v '^$' | sort | uniq -c | sort -rn | head -15
```

Then, for the top entries:

- **Read the size as a first proxy for complexity**, and check a real measure when one is available (cognitive
  complexity from the linter, indentation depth, function count).
- **Cross with the bug history**: `git log --since=... --format=%s -- <file> | grep -ciE '^fix'` counts fixes.
- **Look for change coupling**: files that always change together but live apart point to a missing module or a
  shotgun-surgery smell (`git log --format=%H -- a.ts` intersected with `-- b.ts`).
- Exclude generated files, lock files and changelogs: they churn by design.

## 3. Turning hotspots into work

1. Pick at most three hotspots with a business reason to change them soon (a feature on the roadmap touches them,
   or bugs keep landing there). Refactoring a hotspot nobody will change this quarter does not pay yet.
2. For each, name the smells (smells.md) and the first refactorings. Characterize first if the tests are weak
   (legacy-seams.md).
3. Register each as a ticket with the evidence: change count, size, fix count, what it slows down.
4. Do the refactoring in small pull requests ahead of the feature that needs it (tidy first).

## 4. The ratchet: debt that may only shrink

Some debt is measurable and too big to fix at once: lint warnings, type errors, `any` or `as` counts, `unwrap()`
counts, skipped tests, coverage. Freeze it so that it only improves:

```sh
# .tomorrow-skills/ratchet: <name> TAB <command printing a number> [TAB up]
any-count	grep -rE ':\s*any\b' src --include=*.ts | wc -l
unwrap-count	grep -rE '\.unwrap\(\)' src --include=*.rs | wc -l
coverage	npx vitest run --coverage | grep -oE 'All files[^|]*\|\s*[0-9.]+' | grep -oE '[0-9.]+$'	up
```

`tomorrow-skills ratchet update` records the baseline in `.tomorrow-skills/ratchet-baseline` (commit both);
`tomorrow-skills check` then fails when a metric gets worse, and `ratchet update` locks each gain. Lowering the bar
is a visible hand edit of the baseline. Without the CLI, any script that compares a committed number with the
current one in the project's check does the same.

Choose metrics that are cheap to compute and hard to game. Three good metrics beat ten noisy ones; a metric
people satisfy by moving code around (file length) is a bad one.

## 5. Extract at the third occurrence

Duplication is cheaper than the wrong abstraction (Sandi Metz). Two similar pieces of code may diverge; wait for
the third occurrence, when the shared shape is clear, then extract. Exception: duplicated knowledge that must stay
in sync (a business rule, a validation, a constant) is extracted at the second.

## Red flags

- A refactoring plan built from taste ("this module is ugly") with no change data behind it.
- A ratchet baseline edited upwards in the same commit as the code that made it worse.
- Refactoring the top hotspot when nobody plans to touch it.

## Checks

- The ratchet holds: `tomorrow-skills ratchet check` exits 0 (when the project has `.tomorrow-skills/ratchet`).
- A refactoring proposal names its hotspot evidence (changes, lines, fixes): manual.
