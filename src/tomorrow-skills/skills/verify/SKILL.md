---
name: verify
description: Prove a change works before saying it does - run the project's checks after the last edit, read their output, map each acceptance criterion to evidence, and check the diff behind a subagent's success report. Use before claiming a task is done, fixed or passing, before committing, pushing or opening a pull request, after a subagent reports back, and on "ça passe ?", "c'est bon ?", "does it work?", "is it green?". Not for writing tests (testing), diagnosing a failure (debug), reviewing someone else's change (review), or verifying a user, email, signature or certificate inside the product.
invocation: auto
---

# Verify

**No "done" without proof.** The checks ran in this session and their output says they pass.

A claim of success costs nothing to make and a lot to retract: the next person builds on it, merges it,
or ships it. The proof is cheap by comparison, so produce it every time, even for the one-line change
that obviously works. Those are the ones that break the build.

## What counts as proof

- **The project's declared verification**, the first that exists: the one the harness declares; the
  command the project's instruction file (`CLAUDE.md`, `AGENTS.md`) names; `.tomorrow-skills/check`;
  else `tomorrow-skills check`, which detects package scripts, Cargo, Go, `make check`. Exit 0 is the bar.
- **The behaviour itself**, when the checks cannot see it: run the command, call the endpoint, open the
  page, and look at the result. A suite that passes while the feature is broken proves the tests.
- **Fresh output.** A run from before your last edit proves code that no longer exists.
- **Read, not skimmed.** The exit code and the summary line, plus any skipped, pending or warning count.

What does not count: "it should work", a type check alone for a behaviour change, a test you never saw
fail, green tests standing in for the spec, or a subagent's report without its diff.
Each kind of claim and the evidence it needs: [claims and evidence](references/claims-evidence.md).

## Steps

1. Run the project's verification after your last edit. Done when it exits 0, or when you have its
   failure in front of you.
2. If it fails, read the first error, not the last line. Fix the cause (no fix without a root cause, see
   `debug`), then run it again. Done when it exits 0.
3. Check the work against what was asked, line by line: each acceptance criterion of the task, ticket or
   plan gets its own evidence. Done when no criterion is left without a command, an output or "not
   verified". Method: [acceptance criteria](references/acceptance-criteria.md).
4. If a hub guided the work and ships a `checklist.md`, run each of its lines. Done when every line is
   proved or marked manual. See [hub checklists](references/checklists.md).
5. If the change has behaviour the checks do not exercise, exercise it yourself. Done when you have seen
   the result you claim.
6. Say what you ran and what it showed, in a sentence or two. What could not be verified (no checks, an
   environment you cannot reach, a manual line) is said plainly, never implied to have passed.

## After a subagent reports

Its "done" is a claim. Before repeating it, look at what changed: record `git rev-parse HEAD` before
delegating, then run `scripts/diff-after-agent.sh <base> [allowed paths...]`. It fails on an empty diff
and on files outside the allowed scope. Then read the diff against the task and run the checks yourself.
Details and the usual lies: [subagent reports](references/subagent-reports.md).

## Red flags

Stop and run the check when you catch yourself writing "should work", "looks good", "probably",
"I'm confident", "done!" before any command ran, or about to commit on a run older than your last edit.
The excuses and their answers: [rationalisations](references/rationalizations.md).

## When there is no check

Say plainly that nothing proves the change, show what you exercised by hand, and propose the smallest
check that would (a test command, a build) for the instruction file or `.tomorrow-skills/check`.

## Where it sits

`plan` writes the criteria, `execute` calls this after each task, `finish` calls it on the final state of
the branch. It never replaces them. Every line of [checklist.md](checklist.md) holds before "done".
Coverage of the domain: [coverage](references/coverage.md).
