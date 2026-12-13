# Root-cause tracing

Read when the error shows up far from where the bad value came from: a null deep in a library, a wrong
total on the invoice page, a file written to the wrong folder.

Sources: obra/superpowers `systematic-debugging` and its `root-cause-tracing.md` (github.com/obra/superpowers,
read 2026-12); Zeller, *Why Programs Fail* (2009), "tracking origins"; Google SRE book, "Effective
Troubleshooting" (read 2026-12).

## Why

The line that throws is where the bad value was used, not where it was made. A guard at the crash site
(`if (!x) return`) silences this crash and lets the bad value reach the next consumer. Fixing at the
origin removes every downstream symptom at once.

## Method

1. **Start at the symptom**: the failing line and the value that is wrong there.
2. **Ask who handed it that value**: the caller, the argument, the field, the query result. Move one
   frame up the stack trace, or one step back in the data flow.
3. **Check the value at that step.** Still wrong: go up again. Right here and wrong one step later: the
   origin is between the two.
4. **Repeat until the origin**: the line that creates the bad value, or the boundary that let it in
   (parsing, deserialisation, a default, a migration, a config read).
5. **Fix there**, then add the guards that make the class of bug loud elsewhere
   ([defense in depth](defense-in-depth.md)).

## Instrumentation when there is no stack trace

- Log at each component boundary on one run (entry and exit of each layer: HTTP, service, repository,
  database), then read where the value turns wrong. One run of logging beats ten guesses.
- Capture the stack where the bad value is created, not where it is used: in JavaScript
  `console.error('where', new Error().stack)`, in Python `traceback.print_stack()`, in Rust
  `std::backtrace::Backtrace::force_capture()`. Write to stderr; test runners may swallow a logger.
- A conditional breakpoint or a watchpoint on the variable finds the write that changes it.
- Remove the instrumentation before the commit (the checklist greps for it).

## Compare with what works

When similar code works (another endpoint, the previous version, a sibling component), list every
difference between the working and the broken path, however small: arguments, order of calls,
configuration, data shape. Read a reference implementation in full before copying its pattern; half of
a pattern is a new bug.

## Worked example

Symptom: `TypeError: Cannot read properties of undefined (reading 'id')` in `renderInvoice`.
Up one frame: `invoice.customer` is undefined. Up again: `loadInvoice` selects without the `customer`
join when `includeArchived` is true. Origin: the archived branch of the query builder drops the join.
Fix the builder, add a test with an archived invoice, and do not add `invoice.customer?.id` in the view.

## Red flags

- The fix is a null check at the line in the stack trace.
- "Fixed" with no sentence that says where the bad value came from.
- Several unrelated guards added "to be safe".
