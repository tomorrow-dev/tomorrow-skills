# Modules and boundaries

Read when deciding where code goes, whether to add an interface, a layer, a package or a service, when two
or more shapes are possible, or when a change keeps touching many files.

Sources: David Parnas, "On the Criteria To Be Used in Decomposing Systems into Modules" (CACM, 1972);
John Ousterhout, *A Philosophy of Software Design* (2nd ed., 2021), chapters 4-7 (deep modules, information
hiding, general-purpose modules, layers); Robert C. Martin, *Clean Architecture* (2017) on the dependency
rule and the acyclic dependencies principle; Martin Fowler, "MonolithFirst" (2015) and "Microservice
Prerequisites" (2014) on martinfowler.com; the former Tomorrow Skills `design` skill (code structure
section); research `skills-veille-2026-12.md` §4.3 (read 2026-12).

## 1. The test of a structure

**Score a design by the files the next three likely changes would touch**, and by how much of the system
someone must understand to make them. Name the three changes from the roadmap, the backlog or the
history (`git log --name-only` on the area), then count, for each shape, the modules each change edits.
The shape with the lowest total and no change crossing a team boundary wins, all else equal.

This replaces taste ("cleaner", "more SOLID") with a number two people can check.

## 2. Principles

- **Deep modules.** An interface much simpler than what it hides. A wrapper that mirrors what it wraps
  (same methods, same arguments) adds a layer to learn and hides nothing: delete it or make it hide a
  decision.
- **Information hiding.** Each module owns one decision likely to change: a file format, a protocol, a
  vendor, a pricing rule, a storage layout. When two modules change together in every feature
  (`git log` shows them in the same commits), they share a decision that belongs in one of them.
- **An interface is justified at its second implementation.** One implementation behind an interface is
  speculation: it costs a file, an indirection and a guess at the abstraction. Add the interface when
  the second implementation arrives (a second payment provider, a fake the test truly needs at a
  boundary you do not own). Flag a single-implementation interface in review, unless it is a seam at an
  external boundary (network, clock, vendor SDK) that tests fake.
- **Dependencies point inward, without cycles.** Domain logic depends on nothing framework- or
  vendor-specific; adapters (HTTP, database, queue, SDK) depend on the domain. A cycle between two
  packages means they are one module or a third one is missing. Check with the language's tool:
  `madge --circular src` or `dependency-cruiser` (TypeScript), `cargo modules` or `cargo depgraph`
  (Rust), `import-linter` (Python).
- **Pull complexity down.** The module absorbs the hard case so its callers do not: sensible defaults,
  errors defined out of existence where the semantics allow (an idempotent delete of a missing row
  succeeds).
- **Names say what.** If no honest name comes, the boundary is probably wrong. `utils`, `helpers`,
  `common`, `manager` are where hidden decisions go to die.
- **The simplest shape that serves known needs.** No plugin system, no generic repository, no event bus
  for one consumer. Extract at the third occurrence, not the first.

## 3. Choosing a shape

1. List what it must do now and what is likely to change (three changes, with their source).
2. Sketch two or three shapes. For each: the modules, what each hides, its interface (signatures), how a
   test reaches it, and where the boundary with the outside world sits.
3. Score each against the three changes (section 1). Note what each shape makes hard.
4. Recommend one with its trade-off. Costly to reverse (a package split, a service, a public API): an ADR
   ([adr](adr.md)).

Done when one shape is recommended against named changes, with the file count for each.

## 4. Monolith, modular monolith, services

| Shape | When | Cost |
|---|---|---|
| One deployable, modules by feature | Default; one team; domain still moving | Discipline on boundaries, enforced by a dependency rule |
| Modular monolith (packages with enforced public APIs) | Several teams, one release train | Tooling to forbid deep imports |
| Separate services | Independent scaling, release cadence or ownership is proven necessary | Network failures, distributed data, versioned contracts, tracing, on-call per service |

Start with the monolith (Fowler, "MonolithFirst"). Split a service out when a boundary has been stable
for months and a measured need (scale, cadence, team) pays for the distributed-systems tax. A service
boundary drawn before the domain is understood is the most expensive refactor there is. Prerequisites
before the first split: automated deploys, monitoring and alerting per service, rapid provisioning.

## 5. Folder layout

- By feature (`orders/`, `billing/`), not by technical layer (`controllers/`, `models/`, `services/`):
  a change then stays in one folder.
- Each feature folder exposes a small entry (`index.ts`, `mod.rs` re-exports, `__init__.py`) and keeps
  the rest private. Deep imports across features (`billing/internal/...` from `orders/`) are a finding;
  forbid them with a lint rule (`no-restricted-imports`, `dependency-cruiser`, Rust visibility
  `pub(crate)`).

## 6. Improving an existing structure

1. Find the friction from evidence: files that change together (`git log --name-only`), modules everyone
   must read, tests that break on every refactor, recurring bugs in one area, hotspots
   (`tomorrow-skills hotspots`).
2. For each problem: an example from the code or the history, a move (merge, split, move a decision,
   invert a dependency), its cost and its gain.
3. Order the moves so each leaves the code working and shippable. The mechanics of each move are
   `code-quality` (refactoring catalogue, tidy first).

Done when each problem has evidence and a step that fixes it.

## 7. Red flags

- An interface with one implementation and no external boundary behind it.
- A layer that passes calls through unchanged (controller → service → repository, each one line).
- A change that needs edits in five folders for one feature.
- `shared/` or `common/` growing faster than any feature.
- A microservice per table, or services that must deploy together.
- A cycle in the dependency graph.
