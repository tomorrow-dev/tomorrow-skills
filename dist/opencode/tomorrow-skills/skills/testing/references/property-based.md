# Property-based testing

Read when testing a parser, serializer, encoder, money or date arithmetic, sorting, a state machine, or
any function with a large input space; or when example tests keep missing edge cases.

Sources: Scott Wlaschin, "Choosing properties for property-based testing"
(fsharpforfunandprofit.com/posts/property-based-testing-2/, re-read 2026-12); Hypothesis docs
(hypothesis.readthedocs.io, Hypothesis 6, read 2026-12); fast-check docs (fast-check.dev, fast-check 4,
read 2026-12); proptest book (proptest-rs.github.io, proptest 1.x, read 2026-12); John Hughes,
"Experiences with QuickCheck" (2016).

## Contents

1. What a property is
2. The seven patterns
3. Writing one
4. Generators
5. Shrinking, seeds and replay
6. Pitfalls

## 1. What a property is

An example test says "for this input, this output". A property says "for every input of this shape, this
holds", and the library generates hundreds of inputs, then shrinks a failing one to the smallest case.
Properties find the edge cases nobody listed: empty strings, unicode, `-0`, `NaN`, huge numbers, the
duplicate key. Keep a few example tests next to them: they document the intent and pin the known cases.

## 2. The seven patterns

Name the pattern in the test's name or a comment; a property that fits none is often a tautology.

| Pattern | Holds when | Example |
|---|---|---|
| Different paths, same destination | Two orders of operations give the same result | `sort(xs.concat(ys))` equals `sort(ys.concat(xs))` |
| There and back again (round trip) | An inverse undoes the operation | `decode(encode(x))` equals `x`; `parse(print(ast))` |
| Some things never change (invariant) | A quantity survives the operation | `sort(xs)` has the same length and multiset as `xs` |
| The more things change (idempotence) | Doing it twice equals once | `normalize(normalize(s))` equals `normalize(s)` |
| Solve a smaller problem (induction) | The result for n follows from n-1 | a list is sorted if its head is smallest and its tail is sorted |
| Hard to prove, easy to verify | Checking the answer is easier than computing it | every element of `split(s, ",")` lacks a comma, and `join` gives `s` back |
| The test oracle | A slower, obviously-right implementation exists | new fast parser agrees with the old one, or with a brute force |

**Every serializer, encoder or parser with a printer gets a round-trip property.** It is the cheapest,
strongest test for that code, and it catches escaping, encoding and precision bugs examples miss.

## 3. Writing one

```ts
import fc from "fast-check";
import { test } from "vitest";

test("cursor round-trips (there and back again)", () => {
  fc.assert(
    fc.property(fc.record({ id: fc.uuid(), createdAt: fc.date({ noInvalidDate: true }) }), (c) => {
      expect(decodeCursor(encodeCursor(c))).toEqual(c);
    }),
  );
});
```

```python
from hypothesis import given, strategies as st

@given(st.lists(st.integers()))
def test_sort_keeps_elements(xs):  # invariant
    assert sorted(my_sort(xs)) == sorted(xs) and len(my_sort(xs)) == len(xs)
```

```rust
proptest! {
    #[test]
    fn duration_round_trips(ms in 0u64..10_000_000_000) {  // there and back again
        prop_assert_eq!(parse_duration(&format_duration(ms)).unwrap(), ms);
    }
}
```

## 4. Generators

- Generate the domain, not just primitives: build records, valid states and command sequences from
  smaller generators (`fc.record`, `st.builds`, `prop_compose!`).
- Constrain by construction, not by filtering: `fc.integer({ min: 1 })` rather than `.filter(n => n > 0)`;
  heavy filtering makes the library give up or test little.
- Include the nasty values on purpose: empty, max length, unicode (`fc.string({ unit: "grapheme" })`,
  `st.text()`), floats with `NaN` and infinities when the code takes floats.
- For stateful code, model-based testing: generate a sequence of commands, run them on the system and on
  a simple model, compare (`fc.commands`, Hypothesis `RuleBasedStateMachine`, `proptest-state-machine`).

## 5. Shrinking, seeds and replay

On failure the library prints the shrunk counterexample and a seed (fast-check `seed` and `path`,
Hypothesis's database and `@reproduce_failure`, proptest's `proptest-regressions/` file). Turn the
shrunk case into a plain example test so it never regresses, and commit proptest's regressions file.
A property failing on CI only must be replayable locally from the printed seed; a run that does not
print one is a flaky test in waiting.

## 6. Pitfalls

- **Tautology:** asserting `add(a, b) === a + b` reimplements the code; it passes whatever the code does.
- **Too weak:** "does not throw" alone. Combine with a real check.
- **Slow generators** or too many runs on CI: keep the default (100) per property, raise it in a nightly.
- **Non-determinism inside the property** (clock, random, network) makes shrinking meaningless.
