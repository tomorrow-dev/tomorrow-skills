# Tidy first?

Read when deciding whether to clean up code before, after or instead of a behaviour change, and which small
tidyings to use. How to split the commits themselves is the `commit` hub's tidy-first reference.

Sources: Kent Beck, *Tidy First? A Personal Exercise in Empirical Software Design* (O'Reilly, 2023), parts I
(tidyings), II (managing) and III (theory: coupling, cohesion, options);
research `skills-veille-2026-12.md` §4.4.

## 1. The idea

Software has two kinds of value: the behaviour it has today, and the options it keeps open for tomorrow's
behaviour. Structure changes do not change behaviour, are usually reversible, and buy options; behaviour changes
spend them. Tidyings are the smallest structure changes: minutes each, safe, and they make the next behaviour
change easier to write and to review.

The question mark matters: tidying is a decision about cost and timing, not a virtue.

## 2. When to tidy

| Timing | When it pays |
|---|---|
| **First** | The tidying makes the behaviour change easier to write or read, and you will touch this code right now. The usual case. |
| **After** | You understand the code better once the change works; you will come back to it soon; tidying first would delay something urgent. |
| **Later** | Big cleanup that is worth doing but not tied to this change: write it down (ticket, debt list) and leave it. |
| **Never** | Code that will not change again, or is about to be deleted. |

Keep tidying first small: if it grows past what the behaviour change needs, stop, ship the behaviour, put the
rest in "later".

## 3. The tidyings (Beck)

- **Guard clauses**: return early on preconditions so the main path is not nested.
- **Dead code**: delete it.
- **Normalize symmetries**: the same thing done one way everywhere.
- **New interface, old implementation**: write the interface you wish you had, implemented by calling the old one.
- **Reading order**: reorder the file so a reader meets things in the order they need them.
- **Cohesion order**: move the elements that change together next to each other.
- **Move declaration and initialization together.**
- **Explaining variables**: name a sub-expression.
- **Explaining constants**: replace a magic number or string by a named constant.
- **Explicit parameters**: pass what a function uses instead of a bag or a global.
- **Chunk statements**: a blank line between the steps of a block.
- **Extract helper**: a block with a clear purpose becomes a function.
- **One pile**: when code is split into pieces that are hard to follow, inline it back into one place first, then
  split it along the right lines.
- **Explaining comments**: write down what you had to work out, where the next reader needs it.
- **Delete redundant comments**: the ones that restate the code.

## 4. Rules that keep it safe

- Tidyings go in their own commits (and ideally their own small pull request), before the behaviour change. The
  reviewer of a tidying only checks that nothing changes.
- Tidy only the code the change touches or reads. Tidying elsewhere is "later".
- Tests green before and after each tidying; a tidying that needs a test changed was not a tidying.
- Batch size: a tidying pull request small enough to review in minutes. Several tiny tidyings in one commit are
  fine when they are of one kind.

## 5. Worked example

Task: send a reminder 3 days before a subscription renews. `renewals.ts` has a nested 60-line function, a magic
`259200000`, and dead code for a removed plan.

- Tidy first, one commit each: delete the dead branch; explaining constant `THREE_DAYS_MS`; guard clauses.
- Behaviour: `feat(renewals): send a reminder three days before renewal` touches 12 lines and a test.
- Later: the module also mixes billing and mail formatting (divergent change). Written as a ticket, not done now.

## Red flags

- A "tidy first" that grows into a redesign before any behaviour ships.
- Tidying code the change never touches, in the same pull request.
- Tidying and behaviour in one commit "because it's small".

## Checks

- Tidying commits precede the behaviour commit and change no test expectation: manual, `git log -p <base>..HEAD`.
