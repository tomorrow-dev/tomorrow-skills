---
name: code-quality
description: Keep code readable and cheap to change - refactor in small named steps under green tests, name code smells and their cure, change untested legacy code through seams and characterization tests, tidy first, keep pull requests small, and review a change (fresh-context reviewer, labelled comments, approve when code health improves). Use on refactor, clean up, simplify, "c'est illisible", "nettoie ce fichier", smells, duplication, untested or legacy code to change, "what should we refactor first", hotspots, a pull request too big to review, "review this", "relis cette PR", review comments to write or answer, a Rust crate's public API against the API guidelines. Not for committing (commit), proving a change works (verify), a bug or failing test (debug), tests for new behaviour (testing), a security review (security), speed (perf), choosing a module or API design (architecture), or dependency upgrades.
invocation: auto
stacks: [ts, rust]
---

# Code quality

Code is read far more often than it is written, and every change pays for the code it lands in. Quality
here means one thing: the next change is cheap and safe. The bar for any change, yours or someone
else's, is that it leaves the code health of the system better, or at least no worse. Not perfect.

## Refactoring

A refactoring changes the structure and keeps every behaviour. That promise is only as good as the
tests that hold it.

1. **Green first.** Run the tests that cover the code you will touch. Untested code goes through the
   legacy steps below before any edit. Done when you have a green run that would catch a change.
2. **Small named steps.** One catalogue refactoring at a time (extract function, rename, move, inline,
   replace conditional with polymorphism...), tests after each. A red test means undo the step, not
   debug it. Done when each step was followed by a green run.
3. **Structure apart from behaviour.** Tidy first, in its own commit, then the behaviour change on top
   (`commit`). The refactoring's name goes in the subject: `refactor(cart): extract computeTotal`.
4. **Stop when the change you came for is easy.** Extract at the third occurrence, not the first; no
   abstraction for a need nobody has. Done when the diff serves the task and nothing else.

## Legacy: changing code without tests

Find the change point, then a seam where behaviour can be sensed or replaced without editing it, break
just enough dependencies to get the code under a test, write characterization tests that assert what it
does today (bugs included), then change and refactor. When the host cannot be tested, sprout or wrap
the new code beside it. A behaviour that looks wrong is a question for the owner, not a fix to slip in.
Done when a test that was seen passing on the old code pins every behaviour the change could reach.
Where to start in a big codebase: `tomorrow-skills hotspots` (churn times size).

## Review

**The author is the worst placed reviewer.** A review in the context that wrote the code is a re-read;
never call it independent.

1. **Pin the change**: the base the user names, else the merge-base with the default branch;
   `git diff <base>...HEAD` is not empty. `scripts/diff-size.sh <base>` flags a change too large to
   review well (default 400 lines). Done when you have the base, the commits and the size.
2. **Find the spec and the standards**: the ticket or spec the commits name, the ADRs it touches, the
   instruction files and contributing guide.
3. **Hand it to a fresh context**: the harness's own cold review when it declares one, else the
   `reviewer` subagent, else `tomorrow-skills review <base>` (a new headless session). Give it the base,
   spec and standards, not your opinion. Done when its report is back.
4. **Check every blocking finding against the code** (a reviewer can be confidently wrong), then brief
   the merger: what the change does, what blocks and why, what is worth a look, the verdict. Done when
   someone who has not read the diff could decide.

**What blocks**: a defect, a broken acceptance criterion, a missing or unfalsifiable test for new
behaviour, a contradicted spec or ADR, a security hole, a change that makes code health worse.
Style the linter does not enforce, and taste, never block: label them `nit` and propose a lint rule.

**Comments** carry a label and say whether they block: `issue (blocking): ...`, `suggestion (non-blocking): ...`,
`nitpick: ...`, `question: ...`, `praise: ...`. Comment on the code, never the person; say why; offer the fix.

**Receiving a review**: check each finding against the code; fix what is real, answer what is wrong with
evidence rather than agreement, then verify again.

## When the situation is

| Situation | Read |
|---|---|
| Hard-to-read code: names, long functions, nesting, comments | [readability](references/readability.md) |
| Something feels wrong but has no name | [smells](references/smells.md) |
| Choosing and running a refactoring safely; large or parallel changes | [refactoring catalog](references/refactoring-catalog.md) |
| Tidy before, after, later or never; which tidyings | [tidy first](references/tidy-first.md) |
| Untested code, a class that cannot be instantiated in a test | [legacy seams](references/legacy-seams.md) |
| Where to refactor first; debt that must only shrink | [hotspots and ratchet](references/hotspots-ratchet.md) |
| Reviewing, what to look at, review speed, receiving a review | [review](references/review.md) |
| Writing or wording review comments | [review comments](references/review-comments.md) |
| A pull request too large, splitting it | [change size](references/change-size.md) |
| "Just a quick refactor", "LGTM", "rewrite it", "block on style" | [rationalisations](references/rationalisations.md) |
| TypeScript or Rust code, the Rust API guidelines (C-*) | `references/stack-ts.md`, `references/stack-rust.md` |

## Iron laws

- **No fix without a root cause.** Reproduce, explain why it happens, then change the code (`debug`).
- **No "done" without proof.** The checks ran in this session and their output says they pass (`verify`).
- **No secret committed.** Credentials live in the environment or a secret store.

Done when every line of [checklist.md](checklist.md) holds. Coverage: [coverage](references/coverage.md).
