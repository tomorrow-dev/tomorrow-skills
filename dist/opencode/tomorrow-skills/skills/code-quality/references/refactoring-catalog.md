# Refactoring catalogue and method

Read when choosing a refactoring, running one safely, or planning a change too large for one step (a rename
across services, a replaced dependency, a new data shape).

Sources: Martin Fowler, *Refactoring* 2nd ed. (2018) and the online catalogue <https://refactoring.com/catalog/>
(re-read 2026-12); Fowler, "Parallel Change" (Danilo Sato, 2014) and "Branch By Abstraction" (2014) on
martinfowler.com; Paul Hammant, "Branch by Abstraction" (2007); Kent Beck, *Tidy First?* (2023); research
`skills-veille-2026-12.md` §4.4.

## 1. The method

A refactoring is "a change made to the internal structure of software to make it easier to understand and
cheaper to modify without changing its observable behavior" (Fowler). Three conditions make it safe:

1. **Tests that would catch a change**, green before you start. No tests on the code: legacy-seams.md first.
2. **Small steps**, each one a named catalogue entry, each followed by a test run (or at least a compile and the
   fast tests). Small enough that a red result means "undo", not "debug".
3. **No behaviour change in the same step.** Two hats (Beck): while refactoring you do not add features, and
   while adding a feature you do not restructure. Switch hats consciously, and commit at each switch.

Commit after each green step, or after a short run of them, with the refactoring named in the subject:
`refactor(billing): extract function computeVat`. A reviewer then reads it as "nothing should change", and a
bisect can land on it.

## 2. The catalogue entries that matter most

The full list is at refactoring.com/catalog. These cover most everyday work; the mechanics are summarised.

| Refactoring | When | Mechanics in short |
|---|---|---|
| Extract Function | A fragment needs a comment to say what it does | New function named after the intent; move the fragment; pass what it reads; return what it changes; replace |
| Inline Function | The body is as clear as the name, or indirection hides nothing | Check it is not polymorphic; replace each call with the body; remove |
| Extract Variable | A complex expression | Name a part of it; replace the part |
| Inline Variable | The name says no more than the expression | Replace references; remove |
| Change Function Declaration (rename, add/remove parameter) | Name or parameters mislead | Simple: change and update callers. Migration: new function, old one delegates, move callers, remove old |
| Encapsulate Variable | Widely accessed mutable data | Wrap in accessors; then restrict |
| Rename Variable / Field | The name misleads | Editor rename with the language server; compile |
| Introduce Parameter Object | Data clumps in parameter lists | Create the type; add it as a parameter; move fields in one by one |
| Combine Functions into Class / Transform | Functions operate on the same data | Group them; then move behaviour in |
| Split Phase | Code does two different things in sequence | Extract the second phase; introduce an intermediate data structure between them |
| Move Function / Move Field | It lives with the wrong data (feature envy) | Copy to target, adapt, delegate from old, move callers, remove old |
| Slide Statements | Related lines are apart | Move them together, checking nothing in between interferes |
| Split Loop | One loop does two things | Duplicate the loop; remove one concern from each; then extract |
| Replace Loop with Pipeline | A loop builds a collection | `filter`/`map`/`reduce` or iterator adaptors |
| Decompose Conditional | A complex `if` condition and branches | Extract the condition and each branch into named functions |
| Replace Nested Conditional with Guard Clauses | Deep nesting for edge cases | Return early for each special case |
| Replace Conditional with Polymorphism | Repeated switches on a type | A class or enum method per case |
| Introduce Special Case (Null Object) | Many checks for the same special value | One object that carries the special behaviour |
| Separate Query from Modifier | A function returns a value and changes state | Split into two |
| Remove Flag Argument | A boolean selects behaviour | One function per behaviour |
| Replace Primitive with Object | A string or number carries domain rules | A value object or newtype with its validation |
| Replace Type Code with Subclasses / Replace Subclass with Delegate | Variation by type code, or inheritance that no longer fits | Subclasses or delegates; prefer delegation when the variation is on more than one axis |
| Remove Dead Code | Nothing calls it | Delete; the history keeps it |

## 3. Changes too large for one step

When a change cannot be done atomically (many callers, other teams, a deployed schema, a public API), keep the
system working at every commit:

- **Parallel change (expand, migrate, contract)**: add the new form next to the old one (expand), move every
  caller over, one commit or one pull request at a time (migrate), then remove the old form (contract). Works for
  function signatures, API fields, database columns (with `backend-data` for the migration rules).
- **Branch by abstraction**: put an abstraction in front of the thing to replace, move callers onto it, build the
  new implementation behind it, switch (with a flag when it is risky), then delete the old implementation and,
  if it no longer helps, the abstraction.
- **Strangler fig** for a whole subsystem: route one slice of traffic or one feature at a time to the new code.
- Each stage is mergeable on its own and the tests stay green. A long-lived refactoring branch is the thing these
  techniques avoid.

## 4. Tools before hands

- Use the editor's automated refactorings (language server rename, extract, move) over hand edits: they are
  correct by construction more often than you are.
- Codemods (`ts-morph`, `jscodeshift`, `comby`, `ast-grep`, `cargo fix`, `rerast`) for mechanical changes over
  many files; review the diff, run the tests, commit alone.
- Formatting changes go through the formatter, in a commit of their own, never mixed with a refactoring.

## 5. Worked example

Goal: add a loyalty discount to `checkout()`, a 90-line function that computes the subtotal, applies coupons,
adds VAT and charges the card.

1. Tests green (`checkout.test.ts` covers coupons and VAT). Commit nothing yet.
2. Extract Function `subtotal(items)`. Tests green. Commit `refactor(checkout): extract subtotal`.
3. Extract Function `applyCoupons(amount, coupons)`. Green. Commit.
4. Split Phase: compute a `PriceBreakdown`, then charge it. Green. Commit.
5. Now the feature is a one-line addition inside the pricing phase with its own test: commit
   `feat(checkout): apply loyalty discount before VAT`.

## Red flags

- "Refactoring" with no tests running between steps.
- A refactoring step that changed a test's expected value: that was a behaviour change; undo it or move it to its
  own `fix:`/`feat:` commit.
- A refactoring branch that lives for weeks: switch to parallel change or branch by abstraction.
- Renaming by search-and-replace in a typed language where the language server would do it safely.

## Checks

- Tests green after each refactoring commit: `scripts/bisect-check.sh <base>` from `commit` exits 0.
- No `refactor:` commit changes a test expectation: `git log --format=%H --grep='^refactor' <base>..HEAD` then
  `git show <sha> -- '*test*' '*spec*'` per commit shows no changed assertion; manual.
