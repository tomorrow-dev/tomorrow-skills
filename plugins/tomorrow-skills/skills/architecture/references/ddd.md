# Domain-driven design, the useful parts

Read when the domain is complex (many rules, many states, experts who use words the code does not), when
two teams or modules mean different things by the same word, or when deciding where a consistency
boundary goes.

Sources: Eric Evans, *Domain-Driven Design* (2003), parts II and IV; Vaughn Vernon, *Implementing
Domain-Driven Design* (2013) and "Effective Aggregate Design" (2011); Martin Fowler, "BoundedContext"
(2014) and "DDD_Aggregate" (bliki); Alberto Brandolini, *Introducing EventStorming* (Leanpub); Scott
Wlaschin, *Domain Modeling Made Functional* (2018) on making illegal states unrepresentable (read 2026-12).

## 1. When it pays

DDD is worth its ceremony when the complexity is in the **business rules**, not in the plumbing. A CRUD
admin over a few tables does not need aggregates; a billing, scheduling, logistics or insurance core does.
Use the strategic parts (language, contexts) almost always; the tactical parts (aggregates, domain events)
only in the core domain.

## 2. Strategic design

- **Ubiquitous language.** The words domain experts use are the names in the code: classes, functions,
  tables, events, API resources. When the code says `Account` and the experts say `Subscription`, every
  conversation costs a translation and some get it wrong. Keep a glossary (`docs/glossary.md`) when terms
  are contested.
- **Bounded context.** A boundary inside which a word has one meaning. "Customer" in sales (a lead with a
  pipeline stage) and in billing (a payer with a tax id) are two models; forcing one model on both makes
  each worse. A context maps naturally onto a module, a package or a service ([modules](modules.md)).
- **Core, supporting, generic subdomains.** Invest design effort in the core (what differentiates the
  product); build supporting ones simply; buy generic ones (auth, email, payments).
- **Context map.** How contexts relate: shared kernel, customer/supplier, conformist, **anti-corruption
  layer** (a translation module that keeps an external or legacy model out of yours: the right default
  for a vendor API).

## 3. Tactical design

- **Entities** have identity over time; **value objects** are defined by their values and immutable
  (`Money`, `EmailAddress`, `DateRange`). Prefer value objects: they validate once at construction and
  make illegal states unrepresentable (a `NonEmptyList`, a `VerifiedEmail` type).
- **Aggregate**: a cluster changed together under one invariant, with one root that is the only entry
  point. Rules (Vernon): keep aggregates small; reference other aggregates by id, not by object; one
  aggregate per transaction; other aggregates are updated eventually (a domain event, an outbox).
  The aggregate is the consistency boundary: if an invariant spans two aggregates, either they are one,
  or the invariant is eventually consistent and the business agrees.
- **Domain events**: past-tense facts (`OrderPlaced`) that other parts react to. Published reliably
  through an outbox (`backend-data`), versioned like an API ([api-design](api-design.md) section 4).
- **Repositories** load and save whole aggregates. One per aggregate root, not one per table; no generic
  repository over an ORM that already is one.
- **Domain services** for operations that belong to no single entity (a transfer between two accounts).

## 4. Discovering the model

EventStorming: list the domain events on a timeline with the experts, then the commands that cause them,
the actors, the policies ("when X, then Y"), and the read models. Clusters of events around the same
invariant suggest aggregates; changes of vocabulary suggest context boundaries. A two-hour session beats
a week of guessing from the database schema.

## 5. Red flags

- Anaemic model: entities are bags of getters and setters, every rule lives in "services".
- One `User` or `Customer` class with forty fields serving five contexts.
- Aggregates holding other aggregates by reference, loaded whole for every change.
- A transaction that updates three aggregates to keep an invariant.
- Code names that no domain expert would recognise.
- DDD vocabulary (repositories, factories, aggregates) applied to a CRUD screen.
