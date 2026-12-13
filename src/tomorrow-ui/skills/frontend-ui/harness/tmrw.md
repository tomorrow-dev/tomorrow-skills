## In Tomorrow Code

- **Router.** Tomorrow Code's router may inject this core when a turn edits `*.tsx`, `*.jsx`, `*.vue`,
  `*.svelte`, `*.css` or `*.scss`, or asks for a page, a component or a visual change; the steps apply
  unchanged.
- **Ticket criteria.** A ticket that touches a screen carries visual criteria next to the functional ones:
  the direction sentence, "no raw native control", the states to show, the shots at 360, 768 and 1440 in
  both themes. A question about the direction goes to the ticket as a recommendation with its assumption
  and never blocks the session; the mockups of step 2 are attached to the ticket.
- **Browser tool.** When Tomorrow Code declares its own browser tool, use it first for the shots and the
  journeys; `tomorrow-skills shots` and `scripts/ui-check.sh` remain the portable path.
- **Verify tool.** The Verify tool runs the project check; the shots, `slop-lint.sh` and `ui-check.sh` are
  still this hub's proof and their output goes in the ticket's result. No shots: the ticket's result says
  the visual proof is missing and why.
- **Review tool.** The fresh-context judge of step 6 runs through the Review tool with the `browser` agent
  of this module; its first line `VERDICT: ok` or `VERDICT: block` decides whether the
  ticket goes back to its author. A P0 or P1 it reports blocks like a failed criterion.
