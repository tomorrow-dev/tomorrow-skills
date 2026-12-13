# Defense in depth

Read after the root cause is found and fixed, to make the same class of bug impossible or loud at the
other layers it crossed.

Sources: obra/superpowers `systematic-debugging` and its `defense-in-depth.md`
(github.com/obra/superpowers, read 2026-12); "Parse, don't validate", Alexis King (2019).

## Why

The origin fix closes this path. The bad value crossed several layers silently on its way to the crash;
the next bug will use another path to the same place. Checks at each layer turn a silent corruption into
an early, named error.

## The layers

1. **Entry**: validate input where it enters (request schema, CLI arguments, file parsing), and turn it
   into a type that cannot hold the bad state ("parse, don't validate").
2. **Domain**: the function that relies on an invariant asserts it with a message naming the value
   (`assert(invoice.customer, "invoice has no customer")`, with the id in the message).
3. **Environment guards**: refuse the dangerous operation in the wrong context (never delete outside the
   temp dir in tests, never run a migration against production from a test config).
4. **Storage**: a database constraint (`NOT NULL`, foreign key, `CHECK`, unique index) holds even when
   the code is wrong.
5. **Diagnostics**: the error message carries what the next person needs (the id, the value, the
   expected shape).

## Limits

Add only the layers the bug actually crossed. A guard that swallows (`if (!x) return`) is not defense,
it is the symptom fix again: guards throw or reject, loudly. Every guard has a test, or it rots.
