# Architecture decision records

Read when a choice is costly to reverse, when writing, reviewing or superseding an ADR, when someone asks
"why did we choose X?", or when a pull request adds a dependency, a schema or a public interface.

Sources (read 2026-12): Michael Nygard, "Documenting Architecture Decisions" (Cognitect blog, 2011-11-15);
MADR 4.0.0 <https://adr.github.io/madr/> (2024-09-17); adr.github.io; the `architecture-decision-records`
skill of affaan-m/everything-claude-code (skills.sh, read 2026-12) for decision-moment detection; the
`architecture-decision-records` skill of wshobson/agents (claudeskills.info) for the lifecycle; the
former Tomorrow Skills `adr` skill (v2, absorbed here); research `skills-veille-2026-12.md` §4.3.

## 1. Why

Code shows what was built, never what was rejected or why. Without the reason, the next person either
accepts the decision blindly (and the project freezes around it) or reverses it blindly (and pays again
for what was learned). An ADR is a short letter to that person: one or two pages, kept with the code.

## 2. When to write one

Write one when the choice is **costly to reverse** and there were **real alternatives**:

- a framework, runtime, language or hosting model;
- a datastore, a data model, a tenancy model, an identifier scheme;
- a public interface: an HTTP API, an event schema, a library's exported API, a CLI's flags;
- a new runtime dependency that the code will spread through (an ORM, a state library, an auth provider);
- an authentication or authorisation scheme;
- a convention every file follows (error handling, module layout, versioning strategy);
- a reversal of an earlier decision.

Decision moments to notice in conversation: "we decided to…", "X instead of Y because…", "should we use
A or B?", a plan with a trade-off table, a review comment "why not Z?". When one happens, propose the ADR
rather than letting the reason die in chat.

No ADR for a reversible, local choice (a helper's name, a library swapped in an hour, a refactor behind
a stable interface): the commit message is enough. Rule of thumb: if undoing it would take more than a
day or touch more than one team's code, it gets an ADR.

## 3. Writing it

1. **Number it from the default branch**, not the working tree: the highest number in the ADR folder on
   `main` plus one, four digits, `NNNN-lowercase-slug.md`. Check again before pushing: parallel branches
   collide. `scripts/adr-lint.sh` reports a duplicate number.
2. **One decision per ADR.** Two decisions in one file cannot be superseded separately.
3. **Context first, neutral.** The forces, constraints and numbers, written so that someone who disagrees
   with the outcome would still sign the context.
4. **At least two real alternatives**, each with what it offers and its cost. "Do nothing" counts when it
   is credible. A straw man (an option nobody would pick) does not count: if you cannot name a serious
   rival, either the decision is obvious and needs no ADR, or you have not looked.
5. **The decision in plain words**, starting "We will…", readable by a non-developer, with the reason that
   tipped it.
6. **Consequences include the bad ones**: what becomes harder, slower, more expensive, what is locked in,
   what must now be maintained. An ADR with only upsides was not thought through; reviewers treat it as
   unfinished.
7. **Confirmation**: how compliance is checked (a lint rule, a test, a dependency rule, a metric) and,
   when useful, a date to revisit.
8. **Link both ways**: the spec or ticket names the ADR; the ADR names its spec. A superseding ADR names
   the one it replaces.

Template: [adr-template](adr-template.md). Done when someone who missed the discussion could explain the
choice and its cost from the file alone.

## 4. Statuses and lifecycle

| Status | Meaning | Who sets it |
|---|---|---|
| `proposed` | Written, under discussion; work that depends on it waits | the author |
| `accepted` | Agreed; the code follows it | a person who owns the decision |
| `rejected` | Considered and turned down; kept so it is not proposed again blindly | the owner |
| `deprecated` | No longer applies, nothing replaces it | the owner |
| `superseded` | Replaced; names its successor (`superseded-by: NNNN`) | the author of the successor |

- **An accepted ADR is immutable** except for its status line and `superseded-by`. To change the
  decision, write a new ADR that supersedes it. Typos may be fixed; meaning may not.
  `scripts/adr-lint.sh --base main` fails when an accepted ADR changed beyond its status.
- Never delete an ADR: a superseded one still explains why the code looked the way it did.
- A proposed ADR is the place for the debate (review comments on its pull request). Accepting it is a
  human gate when the decision is costly to undo (proportionate gates, `docs/internal/skill-writing.md`).

## 5. The review flag

A pull request that adds any of these without an ADR, or without a link to an existing one, gets a
review finding (non-blocking for proposed work, blocking once the change merges a public contract):

- a new runtime dependency in `package.json`, `Cargo.toml`, `pyproject.toml`, `go.mod` (not dev tools);
- a new table, a new schema, a new datastore, a migration that changes a column's meaning;
- a new public interface: an OpenAPI path, an exported function of a published package, an event type,
  a webhook payload, a CLI flag.

Check: `git diff --name-only <base>` touches one of those files and `git diff <base> -- <adr folder>`
is empty, and the description links no ADR. See [checklist](../checklist.md).

## 6. Folder and index

- One folder: `docs/adr/` by default; follow the project if it already has one (`docs/decisions/`,
  `doc/adr/`, `docs/architecture/decisions/`). `adr-lint.sh` finds the usual ones.
- An index (`README.md` in the folder) with number, title and status helps once there are more than ten.
  It is generated or updated in the same pull request; the linter skips it.
- Large projects may group by area in subfolders; numbers are then unique per folder (MADR).

## 7. Reviewing an ADR

- Are the alternatives real and is each one's cost stated fairly?
- Does Context hold numbers where they exist (load, size, budget, deadline)?
- Is there at least one bad consequence, and is the follow-up work ticketed?
- Is the decision reversible after all? Then a commit message would do.
- Does it contradict an accepted ADR without superseding it?

## 8. Red flags

| Sign | What it means | Do |
|---|---|---|
| One option, or a straw man | Decision made before the ADR | Name the strongest rival and its real advantage |
| Only upsides | Costs not looked at | Add what gets harder and what is locked in |
| An accepted ADR edited to match new code | History rewritten | Revert, write a superseding ADR |
| ADR written after the merge "for the record" | The debate never happened | Still write it; mark the alternatives honestly |
| ADR for a variable name or a one-hour swap | Noise that buries real decisions | Commit message instead |
| Two decisions in one file | Cannot supersede one alone | Split |
| Number taken from the working tree | Collision with a parallel branch | Renumber from `main` |
