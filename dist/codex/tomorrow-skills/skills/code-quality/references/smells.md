# Code smells

Read when something in the code feels wrong but has no name yet, when writing a review finding about design, or
when choosing which refactoring to apply.

Sources: Martin Fowler with Kent Beck, *Refactoring* 2nd ed. (2018), chapter 3 "Bad Smells in Code" (24 smells);
refactoring.com/catalog (re-read 2026-12); Google Engineering Practices, "What to look for in a code review"
(over-engineering) <https://google.github.io/eng-practices/review/reviewer/looking-for.html> (re-read 2026-12).

## How to use a smell

A smell is a hint, not a verdict: it says where to look, and the codebase's own standards win when they disagree.
Name it in the finding (the name lets the author look it up), say what it costs here, and propose the smallest
refactoring that removes it. "Feature envy: `Invoice.total()` reads five fields of `Order` and none of its own;
move it to `Order` (Move Function)."

## The catalogue (Fowler, 2nd ed.)

| Smell | What you see | Usual cure |
|---|---|---|
| Mysterious Name | You cannot tell what it does from its name | Change Function Declaration, Rename Variable, Rename Field |
| Duplicated Code | The same logic in several places | Extract Function, Slide Statements, Pull Up Method; extract at the third occurrence |
| Long Function | You need comments to mark the sections | Extract Function, Replace Temp with Query, Decompose Conditional, Split Loop |
| Long Parameter List | Callers struggle to pass arguments in the right order | Introduce Parameter Object, Preserve Whole Object, Remove Flag Argument |
| Global Data | Anything anywhere may change it | Encapsulate Variable, then narrow its scope |
| Mutable Data | A change here breaks a reader there | Encapsulate Variable, Split Variable, Separate Query from Modifier, Change Reference to Value |
| Divergent Change | One module edited for unrelated reasons (schema and pricing rules) | Split Phase, Extract Class, Move Function |
| Shotgun Surgery | One change forces small edits in many modules | Move Function, Move Field, Combine Functions into Class, Inline Function |
| Feature Envy | A function uses another object's data more than its own | Move Function, Extract Function then move |
| Data Clumps | The same few values always travel together | Introduce Parameter Object, Extract Class |
| Primitive Obsession | Strings and numbers stand for money, ids, phone numbers, states | Replace Primitive with Object, Replace Type Code with Subclasses, value objects, branded or newtypes |
| Repeated Switches | The same `switch`/`match` on a type code in several places | Replace Conditional with Polymorphism, a method on the enum |
| Loops | A loop whose intent hides in its body | Replace Loop with Pipeline (`map`, `filter`, iterators) |
| Lazy Element | A class or function that does too little to earn its name | Inline Function, Inline Class, Collapse Hierarchy |
| Speculative Generality | Hooks, parameters, abstract classes for needs nobody has | Collapse Hierarchy, Inline Function, Change Function Declaration, Remove Dead Code |
| Temporary Field | A field set only in some circumstances | Extract Class, Introduce Special Case |
| Message Chains | `a.b().c().d()` | Hide Delegate, Extract Function then Move Function |
| Middle Man | A class that only delegates | Remove Middle Man, Inline Function |
| Insider Trading | Modules trading private data | Move Function, Move Field, Hide Delegate, Replace Subclass with Delegate |
| Large Class | Too many fields, too many responsibilities | Extract Class, Extract Superclass, Replace Type Code with Subclasses |
| Alternative Classes with Different Interfaces | Two classes doing the same thing with different method names | Change Function Declaration, Move Function, Extract Superclass |
| Data Class | Fields and accessors, no behaviour; logic lives elsewhere | Encapsulate Record, Remove Setting Method, Move Function into it |
| Refused Bequest | A subclass ignores most of what it inherits | Push Down Method, Replace Subclass with Delegate, Replace Superclass with Delegate |
| Comments | A comment explains what tangled code does | Extract Function, Rename, Introduce Assertion; keep comments for why |

## Smells beyond the book

- **Dead code**: unused exports, branches that cannot run, flags always on. Remove it; version control keeps it.
  Tools: `knip` (TypeScript), `cargo machete` and the compiler's `dead_code` lint (Rust), `vulture` (Python).
- **Boolean blindness and impossible states**: a struct of optional fields where some combinations are invalid.
  Make the invalid state unrepresentable (discriminated union, enum).
- **Error swallowing**: `catch {}` or `let _ =` on a `Result`. Handle, propagate, or log with context and say why.
- **Tests that test the implementation**: mocks of internal collaborators, assertions on private calls. They block
  every refactoring. Test through the public behaviour (`testing`).
- **Stringly-typed configuration** read all over the code: parse once at the edge into a typed object.

## Worked example

```ts
function shippingCost(street: string, city: string, zip: string, country: string, weightKg: number) { ... }
function taxRate(street: string, city: string, zip: string, country: string) { ... }
function label(name: string, street: string, city: string, zip: string, country: string) { ... }
```

Smell: Data Clumps (the four address fields travel together in every signature), with Primitive Obsession on
`country`. Cure: Introduce Parameter Object `Address`, then move address formatting onto it. One refactoring per
commit, tests green after each.

## Red flags

- A finding that says "this is messy" without naming what or proposing a fix.
- Fixing a smell in code the change does not touch, in the same pull request.
- Treating a smell as a rule ("functions over 20 lines are forbidden") the project never agreed to.

## Checks

- Each design finding names the smell and a catalogue refactoring: manual, read the review.
