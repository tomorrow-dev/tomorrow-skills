---
name: design
description: Design what people see and what code depends on - give an interface a chosen visual direction, real components and proof in screenshots, or shape modules with small interfaces and find where an architecture hurts. Use when a ticket builds or reshapes a page, screen or component, on "direction artistique", "fais-le beau", "maquette", "refais l'écran", "comment structurer ça", "c'est quoi la bonne interface", "improve the architecture", and during frame when the look or the shape is the question.
disable-model-invocation: true
---

# Design

Good design keeps the next step cheap: for a person, the next thing they want to do on the screen; for a
developer, the next change to the code. Both fail the same way, by shipping the first thing that works.

## Interfaces people see

The floor is a page a designer would sign, not a page that merely functions. A form of raw browser
controls stacked in one column passes every functional test and still says "nobody designed this". The
counter-example to keep in mind, and the detail of every rule below, are in
[`interfaces.md`](interfaces.md): read it before building or reviewing any screen.

1. **Find the base.** Look for the project's design system: tokens, a component library, a theme file,
   existing screens that look intended. Reuse it before inventing anything. Done when you know what
   exists, or that nothing does.
2. **No base yet: let the person choose.** Build two or three directions as small HTML mockups (an
   artifact or a static page each) on the ticket's real content, different enough to be a real choice,
   and ask which one. The choice becomes the project's base (tokens in one file). Done when a direction
   is picked, or the person said to go on your recommendation.
3. **Choose the direction before the code.** Ground it in the subject (who uses it, for what, in what
   state of mind), then fix tone, typefaces and scale, a palette of four to six named colors with their
   dark counterparts, density, and one motif that makes the screen recognisable. Announce it in one
   sentence on the ticket. Check it against the generic defaults listed in `interfaces.md`; a choice you
   would have made for any brief is not a choice. Done when the sentence and the tokens exist.
4. **Build on components, never on browser defaults.** No raw native control is visible: date, select,
   checkbox, radio, file, range and fieldset are styled to the tokens or replaced by an accessible
   component of the project. Buttons have primary, secondary and ghost; fields have their states; every
   list, tab and panel has its empty, loading and error state. Done when the page holds no unstyled
   control and every state can be shown.
5. **Lay it out.** A grid, a clear first read, spacing from a token scale, text kept under about 75
   characters, from 360 px to desktop, light and dark. Done when the screen reads in the order that
   matters at both ends.
6. **Loop until it holds.** Render it (preview or dev server), then take a screenshot of the URL at
   1440 px and at 360 px, each in light and dark, with whatever browser tool the harness offers (the
   host's own, a browser MCP server, a CLI: one line each in `interfaces.md`). No capture tool at all:
   the work is not done; say so on the ticket and stop there. Score the four shots on the ten criteria of `interfaces.md`,
   out of 5 each; fix every criterion under 4 and go round again. Stop when all are at 4 or more, or after
   three rounds, saying what stays under 4. Done when the last round's scores and shots are on the ticket.
7. **Fresh eyes judge.** Hand a subagent in a fresh context only the dossier: the four shots, the ticket,
   the direction sentence and the validated mockup or reference screens, and the scoring grid. It scores
   without seeing the code or your scores; a criterion it puts under 4 sends you back to step 6. Done
   when its scores are on the ticket next to yours.

References beside this file: [`patterns.md`](patterns.md), accessible component patterns to adapt to the
project's tokens (field, select, date, tabs, buttons, card, list row, empty, loading, error);
[`examples.md`](examples.md), before and after, the counter-example first. The project's own direction
and validated mockup outrank both.

**With the other skills.** In `frame` and `plan`, a ticket that touches a screen carries visual criteria next to the
functional ones: the direction sentence, "no raw native control", the states to show, the four shots.
Contrast at AA is a floor, not a design criterion. `verify` counts the shots as proof like any other
check: no scores and shots, not done. The review (`code-quality`) looks at the shots against the direction and the critique, in a fresh
context, and a raw native control or a missing state blocks like a broken criterion. For journeys and
accessibility in depth, the `ui` skill.

## Code structure

The test of a structure is how much code the next three likely changes will touch, and how much of the
system someone must understand to make them.

- **Deep modules.** An interface much simpler than what it hides. A thin wrapper that mirrors what it
  wraps adds a layer to learn and hides nothing.
- **Information hiding.** Each module owns a decision (a format, a protocol, a policy). Two modules that
  change together for every feature share a decision that belongs in one of them.
- **Seams** where change is likely and the tests should live, not everywhere.
- **Names that say what.** If no honest name comes, the boundary is probably wrong.
- **The simplest thing that serves known needs.** A second implementation is the moment for an
  interface, not the first.

Designing something new: list what it must do and what is likely to change; sketch two or three shapes
(modules, what each hides, its interface, how a test reaches it) and compare them on the next likely
changes; recommend one with its trade-off, an ADR (`adr`) when it is hard to reverse. Done when one shape
is recommended against named changes.

Improving what exists: find the friction from evidence (files that change together in `git log`, modules
everyone must read, tests that break on refactors, recurring bugs), propose a move for each with its cost
and gain, and order them so each step leaves the code working. Hand the sequence to `plan`. Done
when each problem has an example from the code or the history and a step that fixes it.
