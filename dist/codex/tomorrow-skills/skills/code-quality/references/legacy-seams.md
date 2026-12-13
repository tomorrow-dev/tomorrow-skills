# Legacy code: seams and characterization tests

Read when the code you must change has no tests or weak ones, when a class cannot be built in a test harness, or
when a fix is urgent in code nobody understands.

Sources: Michael Feathers, *Working Effectively with Legacy Code* (Prentice Hall, 2004): chapter 2 (the legacy
code change algorithm), 4 (the seam model), 6 ("I don't have much time": sprout and wrap), 13 (characterization
tests), 25 (dependency-breaking techniques); Llewellyn Falco, Approval Tests <https://approvaltests.com>
(re-read 2026-12); Fowler, "Strangler Fig Application" (2004, updated 2024) on martinfowler.com. The
`tomorrow-legacy` module (`legacy` skill) covers the takeover of a whole codebase: survey, debt tickets, ratchet.

## 1. Definitions

- **Legacy code** is code without tests (Feathers). Age and style do not matter: without tests you cannot know
  whether a change kept the behaviour.
- **Seam**: a place where you can alter behaviour without editing in that place. Every seam has an **enabling
  point** where you choose which behaviour runs.
  - Object seam: a call through an interface or an overridable method; enabled where the object is created
    (constructor argument, factory). The usual one in TypeScript, Rust (traits, generics), Java, C#.
  - Link seam: the module or library that gets loaded or linked (module mocking in a test runner, a test double
    crate behind a feature flag, a `cfg(test)` module).
  - Preprocessing seam: macros and conditional compilation (C, C++, Rust `cfg`).
- **Characterization test**: a test that records what the code does now, not what it should do.

## 2. The legacy code change algorithm

1. **Identify change points**: the exact functions the change will touch. Read, grep the callers, sketch the
   effects (what values and outputs a change here can reach).
2. **Find test points**: where you can observe those effects. A **pinch point** is a narrow place (one function,
   one endpoint) through which most effects pass: test there and cover many change points at once.
3. **Break dependencies** just enough to get the code into a test harness (§4). Prefer the safest, smallest
   technique, done with the editor's automated refactorings, without tests yet: this is the one moment you change
   code unprotected, so keep each edit mechanical and reviewable.
4. **Write characterization tests** at the test points (§3).
5. **Make the change and refactor**, under those tests, in small steps (refactoring-catalog.md).

## 3. Writing characterization tests

1. Call the code through the test point with a realistic input.
2. Assert something you know is wrong (`expect(result).toBe("??")`).
3. Run it. The failure tells you the actual output. Put that value in the assertion.
4. Repeat for each path the change can reach: boundaries, empty input, error branches, the odd case from the
   bug tracker. Coverage of the changed lines tells you which paths are still dark.
5. A behaviour that looks wrong stays pinned as it is, with a comment `// current behaviour, see #123`, and a
   question to the owner. Fixing it is a separate, decided change.

For wide outputs (reports, HTML, JSON payloads, invoices) use a **golden master** or approval test: record the
full output for a set of inputs once, review the recorded file as code, and fail on any difference. Snapshot tools:
Vitest/Jest `toMatchSnapshot`, `insta` (Rust), ApprovalTests (many languages). Fix time, randomness, locale and
ordering first, or the snapshot flickers.

## 4. Breaking dependencies

The common blockers and the technique that removes each (Feathers, chapter 25):

| Blocker | Technique |
|---|---|
| The constructor connects to a database, network or file system | Parameterize Constructor (pass the dependency in, keep a default), Extract Interface for it |
| A method calls a static or global service | Extract and Override Call; Introduce Instance Delegator; Encapsulate Global References |
| A method creates its collaborator with `new` | Extract and Override Factory Method; Parameterize Method |
| A parameter type is hard to build (a request, a framework context) | Adapt Parameter (a thin interface over what you need); Extract Interface |
| A huge method you cannot test in place | Break Out Method Object (the method becomes a class whose fields are its locals) |
| A singleton | Introduce Static Setter (test only), then move to injection |
| A whole third-party API spread through the code | Skin and Wrap the API: an interface of your own in front of it |
| Logic stuck in a class that cannot be instantiated | Expose Static Method for the logic that uses no state; Pull Up Feature into a testable class |

In dynamic languages and modern test runners, module mocking is a link seam that avoids editing the code at all;
use it to get the first tests in, then move to an object seam if the code will keep changing.

## 5. When there is no time: sprout and wrap

You must add behaviour now and cannot get the host under test today:

- **Sprout method / sprout class**: write the new behaviour as a new function or class, fully test-driven, and call
  it from the legacy code with one line. The old code stays untested, but the new code is not.
- **Wrap method**: rename the old method, create a new one with the old name that calls the old one plus the new
  behaviour (logging, auditing, a notification). **Wrap class**: a decorator around the legacy class.
- Both leave the legacy code a little worse structured, on purpose. Note it as debt ("later" in tidy-first.md).

## 6. Other techniques

- **Scratch refactoring**: refactor freely to understand the code in a throwaway worktree
  (`git worktree add ../scratch`), then remove the worktree. What you learnt stays; none of the edits do.
- **Effect sketch**: a quick graph of which variables and methods affect which, to find pinch points.
- **Strangler fig**: for a subsystem too far gone, route one feature at a time to new tested code and retire the
  old path when nothing uses it.
- A rewrite from scratch is rarely the answer: the old code encodes years of fixed bugs and edge cases nobody
  wrote down. Characterize, then replace piece by piece.

## 7. Worked example

Add an audit log line every time `OrderService.process()` (600 lines, no tests) completes. Its constructor opens a
database connection.

1. Change point: the end of `process()`. Test point: `process()` itself; its output is the saved order.
2. Break the dependency: Parameterize Constructor so the repository can be passed in; the default keeps
   production unchanged. Extract Interface `OrderRepository`.
3. Characterize: three tests through `process()` with an in-memory repository, asserting the saved orders
   recorded from the current behaviour (including the odd rounding, pinned and reported).
4. Sprout class `OrderAudit` with its own tests; one call at the end of `process()`.
5. Commits: `refactor(orders): inject the order repository`, `test(orders): characterize process`,
   `feat(orders): audit completed orders`.

## Red flags

- "I'll add tests after the change." Then nothing proves the change kept the rest.
- "Let's rewrite it, it's faster." See §6.
- A characterization test edited to match the new output without a decision that the old one was wrong.
- Dependency-breaking edits mixed with the behaviour change in one commit.

## Checks

- A characterization test touching the changed function exists and passed on the old code: run the new tests
  against the base (`git stash; <test cmd>; git stash pop`, or a worktree on `<base>` with the tests copied in);
  manual.
- Dependency-breaking commits are `refactor:` and change no assertion: manual.
