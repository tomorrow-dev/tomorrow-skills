# ADR template

Read when writing an ADR. Copy everything below the line into `docs/adr/NNNN-<slug>.md` (or the project's
ADR folder), replace each `<...>`, and delete the guidance in italics. Method and rules: [adr](adr.md).
The shape follows Nygard (2011) with the fields MADR 4.0.0 (2024-09) found useful; `scripts/adr-lint.sh`
reads the frontmatter `status`, the Alternatives heading and the Consequences heading.

---

```markdown
---
id: NNNN
title: <the decision, as a sentence: "Store sessions in Postgres, not Redis">
status: proposed
date: <YYYY-MM-DD>
deciders: <who decides; a person for anything costly to undo>
spec: <ticket, spec or none>
supersedes: <NNNN or none>
---

## Context

<The forces at play, stated neutrally: the problem, the constraints (load, team, budget, deadline,
compliance), what made a decision necessary now. Numbers where they exist.>

## Decision drivers

- <The two to five criteria the options are judged on, most important first.>

## Alternatives considered

- **<Option A, the one chosen>:** <what it offers>. Against: <its cost>.
- **<Option B>:** <what it offers>. Against: <why not>.
- **<Do nothing / keep the current way>:** <when credible>. Against: <why not>.

## Decision

<We will ... In plain words a non-developer can follow, with the one reason that tipped it.>

## Consequences

- Good: <what becomes easier>.
- Bad: <what becomes harder, slower, more expensive; what we now have to maintain; what is locked in>.
- <Follow-up work this creates, with its ticket.>

## Confirmation

<How we will know the decision is followed and still right: a lint rule, a test, a dependency check,
a metric and its threshold, a date to revisit.>
```
