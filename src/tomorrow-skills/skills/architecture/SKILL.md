---
name: architecture
description: Decide and record hard-to-reverse technical choices - compare real alternatives and write an ADR, shape modules and interfaces, design HTTP APIs (resources, compatibility, Problem JSON errors, cursor pagination) and data models (datastore, schema, tenancy, DDD boundaries). Use when choosing between frameworks, libraries, datastores or architectures, adding a runtime dependency, a table or schema, a public interface (OpenAPI, route handler, exported API, event), on "which database", "A or B?", "write an ADR", "note cette décision", "on change d'avis sur", "comment structurer ça", "design the API", "is this a breaking change", docs/adr/, openapi.yaml, a Next.js data access layer, a Supabase schema, a Rust crate's public API. Not for visual or UI design (frontend-ui), refactoring existing code (code-quality), writing migrations, RLS policies or webhook handlers (backend-data), a security review (security), API reference docs (docs), dependency upgrades (maintenance).
invocation: auto
stacks: [nextjs, supabase, rust]
---

# Architecture

Code shows what was built, never what was rejected or why. A hard-to-reverse choice made without its
alternatives and costs written down gets re-litigated or blindly undone by the next person. The bar:
**every costly-to-reverse decision names at least two real alternatives and at least one negative
consequence, in an ADR**; every public interface keeps its promises to the clients already using it.

## Is it an architecture decision?

Costly to reverse (more than a day to undo, or more than one team's code): a framework, datastore, data
or tenancy model, public interface, new runtime dependency, auth scheme, a convention every file follows.
Then this hub applies. A reversible, local choice (a helper's name, a library swapped in an hour) needs
only a commit message: say so and move on.

## The loop

1. **Frame the forces.** The problem, constraints and numbers (load, size, budget, deadline, team), and
   the three changes most likely next. Facts from the repository first; ask only for decisions. Done
   when the context fits in a paragraph someone who disagrees would still sign.
2. **Two or more real alternatives.** Each with what it offers and its cost; "do nothing" when credible.
   No straw man: name the strongest rival's real advantage. Done when each option has a cost written.
3. **Score them** against the drivers and the three likely changes: count the modules each change would
   touch ([modules](references/modules.md)). Done when the table exists.
4. **Recommend one** with its trade-off and the bad consequences it brings. The user decides what is
   costly to undo; give the recommendation so "yes" accepts it.
5. **Record it.** An ADR in the project's ADR folder, numbered from the default branch, status `proposed`
   until a person accepts it: [adr](references/adr.md), [template](references/adr-template.md). Done
   when `scripts/adr-lint.sh` exits 0.

A user in a hurry gets the recommendation first and the ADR in the same answer; skipping the record is
the one shortcut that costs more later than it saves now. Excuses and answers:
[rationalisations](references/rationalisations.md).

## Rules that hold

- **An accepted ADR is immutable** except its status; a change of mind is a new ADR that supersedes it.
- **A pull request adding a dependency, schema or public interface without an ADR is flagged** in review.
- **An interface is justified at its second implementation** (or at an external boundary tests fake).
  Flag a single-implementation interface.
- **APIs**: contract first (OpenAPI); plural nouns, no verbs in paths; every operation documents its
  4xx; errors are Problem JSON (`application/problem+json`, RFC 9457), never a stack trace; collections
  paginated by cursor; 429 with `Retry-After`; no breaking change in a minor version (check with
  `oasdiff`). URL or media-type versioning is itself an ADR.
- **Data**: invariants as constraints; `timestamptz`, `bigint`/UUIDv7 keys, no float money; one owning
  module per table; tenancy and a second datastore are ADRs.

## Stacks

When the project uses one, read its `Architecture` section (copied into this skill at build time):
`references/stack-nextjs.md` (one data access model; a `server-only` DAL with `cache()`d
`getCurrentUser` and minimal DTOs; server actions versus route handlers), `references/stack-supabase.md`
(exposed versus `private` schemas, where logic runs, tenancy, generated types),
`references/stack-rust.md` (crates and visibility, traits at the second implementation, `thiserror`
errors, `cargo semver-checks`).

## Scripts

- `scripts/adr-lint.sh [dir] [--base <ref>]`: names, duplicate numbers, status, at least two
  alternatives, a negative consequence, superseded links; with `--base`, an accepted ADR edited beyond
  its status. Exit 1 on a finding, 3 when there is no ADR folder.
- `scripts/api-lint.sh [spec...] [--zalando] [--base <ref>]`: Spectral with this hub's ruleset
  (`scripts/api-ruleset.yaml`) or the project's `.spectral.yaml`; with `--base`, `oasdiff breaking`.
  Exit 3 when Spectral is missing: say the API is unchecked, never that it passed.

## Where to read more

| Situation | Read |
|---|---|
| Writing, reviewing or superseding an ADR; "why did we choose X?" | [adr](references/adr.md), [adr-template](references/adr-template.md) |
| Where code goes, interfaces, layers, monolith or services | [modules](references/modules.md) |
| Adding a library, framework or managed service | [dependencies](references/dependencies.md) |
| Designing or changing an HTTP API, breaking changes, pagination | [api-design](references/api-design.md) |
| Error responses | [problem-json](references/problem-json.md) |
| Choosing a datastore, tables, keys, tenancy | [data-design](references/data-design.md) |
| Complex business rules, contested vocabulary, aggregates | [ddd](references/ddd.md) |
| "Just pick one", "no need for an ADR", "add an interface in case" | [rationalisations](references/rationalisations.md) |

**No "done" without proof**: the linters ran after the last edit and their output says they pass. Every
line of [checklist.md](checklist.md) holds before "done". Domain map: [coverage](references/coverage.md).
