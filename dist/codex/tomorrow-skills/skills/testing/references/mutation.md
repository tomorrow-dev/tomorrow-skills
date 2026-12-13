# Mutation testing

Read when asked whether the tests are good enough, when coverage is high but bugs slip through, or
before merging changes to critical logic (money, auth, permissions, parsing, pricing).

Sources: StrykerJS configuration docs (stryker-mutator.io/docs/stryker-js/configuration/, StrykerJS 9,
re-read 2026-12: `thresholds` default `{ high: 80, low: 60, break: null }`, `--incremental`,
`--mutate` with globs or line ranges); cargo-mutants docs (mutants.rs, `--in-diff`, re-read 2026-12);
mutmut docs (mutmut 3, read 2026-12); PIT (pitest.org); Petrović et al., "Practical Mutation Testing at
Scale" (Google, 2021).

## Contents

1. What it measures
2. When to run it
3. Configuration
4. On the diff only
5. Reading the report
6. Pitfalls

## 1. What it measures

The tool makes small changes to the code (a `>` becomes `>=`, a `+` a `-`, a condition `true`, a return
value empty) and runs the tests against each mutant. A mutant the tests catch is killed; one they do not
is a survivor: a change in behaviour no test noticed. The mutation score is killed over total. Coverage
says a line ran; mutation says a test would notice if it were wrong.

## 2. When to run it

On critical code and on the diff, not the whole repository on every commit: mutation runs the suite once
per mutant, so it is slow. A nightly or pre-merge job on changed files is the usual shape. Skip UI
markup, glue and generated code.

## 3. Configuration

StrykerJS (`stryker.config.json` or `.mjs`):

```json
{
  "testRunner": "vitest",
  "mutate": ["src/**/*.ts", "!src/**/*.test.ts"],
  "thresholds": { "high": 80, "low": 60, "break": 60 },
  "incremental": true,
  "reporters": ["clear-text", "progress", "html"]
}
```

`break` is `null` by default, which never fails the build: set it, or the score is decoration. Start
`break` at the current score on critical modules and ratchet it up. `incremental` keeps
`reports/stryker-incremental.json` and re-tests only mutants whose code or tests changed.

Rust: `cargo mutants` (config in `.cargo/mutants.toml`: `exclude_globs`, `timeout_multiplier`).
Python: `mutmut run` (config under `[tool.mutmut]` in `pyproject.toml`). JVM: PIT with `mutationThreshold`.

## 4. On the diff only

`scripts/mutate-diff.sh <base> [--dry-run]` finds the source files changed since `<base>` (tests
excluded) and runs:

- StrykerJS: `stryker run --mutate <files> --incremental`;
- cargo-mutants: `cargo mutants --in-diff <diff file>`, which tests only mutants overlapping the changed
  lines; a diff that only touches tests runs no mutants.

Exit 0 when the tool passes, 1 when it fails (score under `break`, or a surviving mutant for
cargo-mutants), 3 when there is nothing to mutate or no tool installed, 64 on a usage error. `--dry-run`
prints the command without running it.

## 5. Reading the report

For each survivor, decide:

- **Missing assertion:** the test ran the code but did not check that result. Add the assertion, rerun,
  see it killed.
- **Missing case:** a boundary (`>` vs `>=`) no test hits. Add the boundary example or a property.
- **Equivalent mutant:** the change cannot alter behaviour (a mutated log message, an optimisation).
  Mark it ignored in place (`// Stryker disable next-line <mutator>: reason`, `#[mutants::skip]`) with
  the reason, where the review sees it.
- **Dead code:** no test can kill it because nothing uses it. Delete the code.

Do not chase 100%: aim for no survivor in the logic the change touched.

## 6. Pitfalls

- Timeouts counted as killed hide infinite loops the tests should catch explicitly.
- A flaky suite makes the score noise: fix flakiness first (`flaky.md`).
- Mutating test helpers or fixtures measures nothing; keep them out of `mutate`.
