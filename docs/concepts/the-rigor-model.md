# The rigor model

This page explains the path a change takes under Tomorrow Skills, from an idea to a merged pull request, and why
each step is there. Read it to know what to expect from the agent, and what to ask of it.

## The idea

A senior engineering team does not ship faster because it types faster. It ships faster because it rarely builds the
wrong thing, rarely breaks what worked, and rarely has to explain a change nobody understands. That comes from a
handful of habits: decide before coding, write the decision down, prove the change, keep the history readable, and
have someone else look before it merges.

Coding agents skip those habits by default. They start coding on a guess, call a change done because it compiles,
and commit everything at once. Each shortcut is cheap for the agent and expensive for you: the rework, the
regression found in production, the review of a diff nobody can follow. Tomorrow Skills gives the agent the habits,
as skills it follows, and holds the few rules that cannot bend with git and harness hooks.

## The path of a change

```mermaid
flowchart LR
    A[Idea] --> B[Frame]
    B --> C[Spec and ADRs]
    C --> D[Tickets]
    D --> E[Test-first delivery]
    E --> F[Commit]
    F --> G[Verify]
    G --> H[Review]
    H --> I[Ship]
```

| Step | Skill | What it produces | Why |
| --- | --- | --- | --- |
| Frame | `frame`, `triage`, `grill` | A size, and every open decision settled by the person who owns it | A decision left open gets made silently, halfway through the code, where nobody can review it. |
| Spec and ADRs | `spec`, `adr`, `design` | `docs/specs/<ticket>-<slug>.md` with acceptance criteria; `docs/adr/NNNN-<slug>.md` per hard-to-reverse choice | Code shows what was built, never what was rejected or why. The tests come from the criteria; the review checks against them. |
| Tickets | `to-tickets`, `ready` | Thin vertical slices on the tracker, in delivery order, each ready for someone who missed the conversation | A slice that cuts through every layer can be shown working and reviewed in one sitting. |
| Delivery | `tdd`, `debug` | A test per criterion, seen failing, then passing | A test you never saw fail proves nothing. A bug fix starts from its root cause and a test that reproduces it. |
| Commit | `commit` (automatic) | Small Conventional Commits that each build, with a body that says why | History is read in reviews and bisects far more often than it is written. Release notes come from the subjects. |
| Verify | `verify` (automatic) | `tomorrow-skills check` run after the last edit, and its result stated | A claim of success costs nothing to make and a lot to retract. |
| Review | `review`, the `reviewer` agent | Findings with evidence, from a context that never saw the reasoning | The author reads what they meant, not what they wrote. |
| Ship | `tomorrow-devops` | A pull request for every change, checks the author cannot skip, a release computed from the history | The same rules have to hold on the server, not only on the laptop. |

After the work, `status` says where the project stands in plain words, `docs` brings the living docs in line with
what merged, and `retro` turns what went wrong into at most three process changes for you to approve.

## Size sets the ceremony

Too little process on a risky change ships a mistake nobody wrote down. Too much on a small one teaches the team to
route around the process. So `triage` sizes every request by its risk, not its effort, and the size decides what the
change earns:

| Size | When | What it earns |
| --- | --- | --- |
| S | One module, small, no new dependency, no changed interface, trivially reversible | A branch, a pull request, a test when it changes behavior. No spec. |
| M | A bounded feature or refactor; may add a dependency or change an internal interface | A ticket with acceptance criteria, a light spec, test-first delivery. |
| L | A new subsystem, a data migration, authentication, money, a public interface, anything irreversible or cross-cutting | Framing with real alternatives, an ADR per hard-to-reverse choice, a full spec, tickets of size M or less. A person accepts the spec and the ADRs before work starts. |

Any one criterion is enough for the larger size. A ticket that turns out bigger than its size stops and is split.

## Three iron laws

Most of what the skills ask is judgment: they explain why, and leave the call to the model. Three rules hold without
exception, worded the same way wherever they appear:

1. **No fix without a root cause.** Reproduce, explain why it happens, then change the code.
2. **No "done" without proof.** The checks ran in this session and their output says they pass.
3. **No secret committed.** Credentials live in the environment or a secret store.

The third is held mechanically by the pre-commit hook. The first two are judgment, so the skills hold them. See
[Guards](guards.md) for what blocks and what does not.

## Explicit by default

Only `commit` and `verify` load on their own: they are short, and they protect every change. Every other skill
waits for you to call it. Framing a one-line fix, or reviewing a typo, would make the agent slower than editing
directly, so you decide when a change deserves the ceremony.

## What Tomorrow Skills does not do

It does not run agents. There is no daemon, scheduler, sandbox, budget or model routing in it: that is the
harness's job. Tomorrow Skills declares what proves a change and what needs a person; a harness that understands it,
like [Tomorrow Code](../guides/tomorrow-code.md), enforces it while agents work on their own.

It has no tracker of its own either. Tickets live in `docs/backlog.md` by default, or in a GitHub Project, and
`tomorrow-skills ticket` gives the skills one view of both.

## Next

- [Guards](guards.md): the git hooks, the harness hooks, the secret scan and protected zones.
- [Getting started](../getting-started.md): take a first change through this path.
- [Skills reference](../reference/skills.md): every skill and how to call it.
