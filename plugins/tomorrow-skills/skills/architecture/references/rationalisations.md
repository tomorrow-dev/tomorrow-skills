# Rationalisations

Read when you, the user or a reviewer reach for one of these excuses, or when pressed to skip the decision
record or the alternatives.

Sources: the red flags of [adr](adr.md), [modules](modules.md), [api-design](api-design.md); superpowers'
rationalisation tables (obra/superpowers, read 2026-12) for the form; research `skills-veille-2026-12.md` §5.

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "Just pick one, we don't need an ADR" | The pick takes a minute; the reason is what is lost, and the next person re-litigates it or undoes it | Make the recommendation, and write the short ADR with two alternatives and one cost in the same change |
| "There's only one real option" | Then it costs nothing to name the runner-up and why it lost; usually there is one | Name the strongest rival and its real advantage |
| "We'll write the ADR later" | Later never has the context; the debate is in this conversation now | Write it now, status `proposed` |
| "It has no downside" | Every decision has a cost: lock-in, ops, learning, money | List what gets harder; if truly nothing, it is not a decision worth an ADR |
| "Let's add an interface in case we swap it" | One implementation behind an interface is a guess at the abstraction plus an indirection | Concrete code now; the interface when the second implementation arrives |
| "Microservices so it scales" | Scale is measured, not assumed; services add network failure, distributed data and on-call | A modular monolith with enforced boundaries; split on a measured need |
| "Renaming a field is not really breaking" | Every client deserialising the old name breaks | Add the new field, keep the old, deprecate, remove in the next major |
| "It's internal, versioning doesn't matter" | Internal clients deploy on their own schedule too | Same compatibility rules; `oasdiff` in the check |
| "Return the exception message, it helps debugging" | It helps attackers more; it leaks SQL, paths, versions | Problem JSON with an `instance` id; the detail in logs |
| "Offset pagination is simpler" | It skips and repeats rows under writes and slows down with depth | Cursor pagination from the first release |
| "jsonb so we don't have to design the schema" | You still have a schema, only unchecked and unindexed | Columns for what you query or constrain |
| "Edit the accepted ADR, it's just an update" | Rewrites history the code was built on | A new ADR that supersedes it |
| "Add the library, it's only one function" | You import its upgrades, advisories and bundle forever | Write the twenty lines, or justify it in the table of [dependencies](dependencies.md) |
| "The user is in a hurry" | A one-page ADR is minutes; a wrong datastore is months | Give the recommendation first, the ADR right after, both in this answer |

## Red flags in your own output

- A recommendation with no rejected alternative.
- "Clean", "scalable", "flexible", "best practice" as the only reasons.
- An interface, factory or layer introduced with a single implementation.
- An API change with no compatibility statement.
- An error response that includes `stack`, `trace` or a raw exception message.
