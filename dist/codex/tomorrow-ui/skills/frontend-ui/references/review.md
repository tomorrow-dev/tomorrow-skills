# Review: severities, the grid and the judge

Read when reviewing a UI diff or a screen (yours in the scored loop, or someone else's), and before
handing the dossier to a fresh-context judge.

Sources: the former Tomorrow Skills `design` skill (the ten-criteria grid, scores out of 5, the judge's
dossier) and `ui` skill (fresh eyes, the `browser` agent); Impeccable `critique` and `audit` commands
(scored review and technical report, re-read 2026-12-13); Emil Kowalski `review-animations` and
`improve-animations` (prioritised plans, re-read 2026-12-13); Anthropic `frontend-design` 1.1.1
(self-critique from screenshots, remove one element, re-read 2026-12-13); Google Engineering Practices,
"How to do a code review" (labelled comments). Severity levels follow the common P0-P3 convention.

## Contents

1. What a finding contains
2. Severities P0 to P3
3. Reviewing a diff
4. The ten-criteria grid
5. The scored loop
6. The judge in a fresh context
7. Remove one thing

## 1. What a finding contains

Each finding: where (`file:line`, or the screenshot `360-dark.png` and the element), what is wrong, why
it matters to a user, the fix, and the severity. "The card title overflows at 360 (`Card.tsx:24`): long
project names push the menu off-screen; add `min-w-0` on the text column and `truncate` with a title.
P0." A finding without a fix is a question; label it so. Say what you checked and found fine.

## 2. Severities P0 to P3

| Level | Meaning | Examples | Blocks merge |
|---|---|---|---|
| **P0** | A journey breaks or content is lost | horizontal scroll or overlap hiding a control; text invisible in one theme; a button that does nothing; the main action off-screen on a phone; a focus ring removed with no replacement | Yes |
| **P1** | Visibly wrong, or a designed piece missing | a raw native control; a missing empty, loading or error state; contrast under the floor; layout shift on load; hover-only affordance on touch | Yes, unless the ticket defers it with a reason |
| **P2** | Inconsistent or generated-looking | a literal colour or spacing outside the tokens; two button heights; a slop tell (`scripts/slop-lint.sh` finding); `transition: all`; misaligned edges | No; fix in this change when cheap |
| **P3** | Polish | optical alignment, curly quotes, a tighter heading, a smoother easing | No |

A P0 or P1 is never downgraded to ship: either fix it or write in the ticket why it waits and who owns it.

## 3. Reviewing a diff

1. Read the brief, the direction sentence and `DESIGN.md`; findings are measured against them, not
   against your taste.
2. Run `scripts/slop-lint.sh` on the changed UI files and read every `slop: allow`.
3. Read the components for tokens, states and semantics: [components](components.md),
   [states](states.md), [color-tokens](color-tokens.md).
4. Look at the screenshots (or take them: [browser](browser.md)); most P0s only show there.
5. Write the findings, most severe first, then the grid scores if the change is a screen.

## 4. The ten-criteria grid

Score each criterion out of 5 on the shots (at least 1440 and 360, light and dark): 5 a designer would
sign it, 4 good with a nit, 3 visibly off, 2 or less broken. Under 4 is a fix. Write the scores as a short
list with one line of reason each.

1. **Hierarchy.** One thing reads first, the rest in the order that matters.
2. **Alignment.** Everything sits on the grid's lines, edges shared between blocks.
3. **Spacing.** Every gap from the scale; related things closer than unrelated ones.
4. **Contrast.** Text at the floor, and enough difference between levels to see the structure.
5. **Consistency.** Same component, same look everywhere: heights, radii, colours, type.
6. **States.** Empty, loading, error, hover, focus, disabled: designed and reachable.
7. **Raw native.** No browser-default control visible anywhere, in either theme (any one caps it at 2).
8. **Density.** Right for the use: no wall of controls, no lone field floating in white space.
9. **Mobile.** At 360: no overflow, targets of 44px, the main action reachable.
10. **Dark.** Designed, every element themed, nothing left light or invisible.

Calibrate with [examples](examples.md).

## 5. The scored loop

Render, shoot, score, fix every criterion under 4, shoot again. Stop when all ten are at 4 or more, or
after three rounds, saying which stay under 4 and why. Keep each round's shots and scores; the last round
goes on the ticket or pull request. Scoring your own work is biased upward: that is why the judge exists.

## 6. The judge in a fresh context

The author's eyes have seen the intent and fill the gaps. A subagent in a fresh context (or a new headless
session: `tomorrow-skills review`), given only what a user would see, does not.

The dossier, in one folder or comment, and nothing else:

- the shots named `<width>-<theme>.png` (360, 768, 1440; light and dark), plus the empty, loading and
  error states when the change has them;
- the brief or the ticket's criteria;
- the direction sentence;
- the validated mockup, or two reference screens of the project;
- the grid of section 4.

No diff, no code, no self-scores, no explanation of intent beyond the direction. The judge returns ten
scores with a reason each and the three fixes it would make first. A criterion it puts under 4 sends the
work back to the loop. Where the judge and you disagree by two points or more, the judge's score stands
until a screenshot shows otherwise. The judge may answer "cannot tell from the shots" for a criterion;
then add the shot it needs.

Under a harness with a browser agent, the judge can also drive the app (the `browser` agent of this
module): run the journeys, read the console, and report what a first-time user would trip on, with a
first line `VERDICT: ok` or `VERDICT: block`. Check each of its findings before acting on it.

## 7. Remove one thing

Before calling a screen done, remove one element that does not serve the brief: a divider, a label, a
decoration, a second accent. If nothing can go, say what you considered.
