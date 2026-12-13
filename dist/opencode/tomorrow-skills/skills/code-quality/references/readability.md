# Readability

Read when code is hard to follow (names, long functions, deep nesting, comments), before a cleanup, or when a
review finding is "I could not understand this".

Sources: Google Engineering Practices, "What to look for in a code review" (complexity, naming, comments)
<https://google.github.io/eng-practices/review/reviewer/looking-for.html> (re-read 2026-12); Martin Fowler,
*Refactoring* 2nd ed. (2018), chapter 3; Kent Beck, *Tidy First?* (2023), tidyings "Guard Clause", "Explaining
Variable", "Reading Order"; G. Ann Campbell, *Cognitive Complexity* (SonarSource white paper, 2018, v1.7);
Ousterhout, *A Philosophy of Software Design* 2nd ed. (2021), deep modules and comments.

## 1. What readable means

Readable code lets the next reader answer three questions fast: what does this do, why is it like this, and
what breaks if I change it. "Too complex" in Google's sense means a reader cannot understand it quickly, or a
developer is likely to introduce a bug when changing it. It is judged by a reader who did not write it, which is
why the reviewer's confusion is a finding even when the author can explain the code.

## 2. Names

- A name says what the thing is or does, at the level of the caller: `unpaidInvoices`, not `list2`;
  `sendReminder`, not `process`.
- Length follows scope: `i` in a three-line loop, `pendingRetryCount` across a module.
- One concept, one word, across the codebase: not `fetch`, `get`, `load` and `retrieve` for the same act.
- Booleans read as predicates: `isExpired`, `hasAccess`. Avoid negatives (`isNotDisabled`).
- Units and kinds in the name when the type cannot carry them: `timeoutMs`, `priceCents`.
- A name that needs a comment to explain it is the wrong name. Rename (a structure change, its own commit).

## 3. Functions

- One level of abstraction per function: a function that mixes HTTP parsing, business rules and SQL is three.
- Guard clauses over nesting: return early on the edge cases, keep the main path at the left margin.
- Few parameters; a group that always travels together becomes an object (see smells.md, data clumps).
- No flag arguments that switch behaviour: two functions, or a named option.
- Command-query separation: a function that returns a value does not also change state, unless the name says so.
- Size is a symptom, not a rule. A long function that reads top to bottom as one story can be fine; a short one
  that needs three jumps to understand is not.

## 4. Cognitive complexity

Cognitive complexity (Campbell) counts what makes code hard for a person, not for a machine: each break in the
linear flow (`if`, `else if`, `switch`, loops, `catch`, `goto`, jumps to labels, recursion) adds one, and each
level of nesting adds one more to what sits inside it. Sequences of the same boolean operator count once.
Use it to compare before and after a cleanup, not as a hard gate:

- ESLint: `sonarjs/cognitive-complexity` (default threshold 15).
- Rust: `clippy::cognitive_complexity` (in the `nursery` group, so enable it explicitly).
- Many languages: the project's Sonar or CodeClimate setup, if it has one.

## 5. Comments

- Comments say **why**: the constraint, the rejected alternative, the bug this avoids, the link to the ticket or
  spec. The code says what.
- A comment that restates the code is noise and goes stale; delete it, or replace it by a better name.
- An interface comment (doc comment on a public function) states the contract: inputs, outputs, errors,
  side effects. Ousterhout's test: could a caller use it without reading the body?
- `TODO` carries an owner or a ticket, otherwise it is a wish.
- Commented-out code is deleted: version control keeps it.

## 6. Consistency beats preference

Follow the codebase's existing conventions even where you would choose differently. A file that mixes two
styles is harder to read than either. Changing a convention is its own change, applied everywhere, ideally by a
tool (formatter, codemod, lint rule), and decided with the team.

## 7. Worked example

Before:

```ts
function handle(u, f) {
  if (u) {
    if (u.active) {
      if (f) { return sendMail(u.email, tpl(u, true)); }
      else { return sendMail(u.email, tpl(u, false)); }
    }
  }
  return null;
}
```

After, three named steps (guard clause, remove flag argument, rename), tests green after each:

```ts
function sendWelcome(user: User) {
  if (!user?.active) return null;
  return sendMail(user.email, welcomeTemplate(user));
}

function sendWelcomeBack(user: User) {
  if (!user?.active) return null;
  return sendMail(user.email, welcomeBackTemplate(user));
}
```

## Red flags

- "It's readable to me." The reader that matters did not write it.
- A cleanup that renames, reformats and changes logic in one diff.
- A comment explaining what a cryptic name means, kept instead of renaming.
- A new convention introduced in one file.

## Checks

- Cognitive complexity of the touched functions did not rise: the linter rule above, before and after; manual
  where no tool is set up.
- No commented-out code added: `git diff <base> | grep -E '^\+\s*(//|#)\s*[a-zA-Z_]+\(.*\);?\s*$'` prints nothing.
