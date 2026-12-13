# Heuristic review with Nielsen's ten heuristics

Read when asked to review the usability of a screen, a flow or a prototype ("UX review", "is this flow
clear?", "what would trip a user?"), or before shipping a new journey.

Sources: Jakob Nielsen, "10 Usability Heuristics for User Interface Design" (1994, updated 2024-01-30,
www.nngroup.com/articles/ten-usability-heuristics/, re-read 2026-12); Nielsen, "Severity Ratings for
Usability Problems" (1994, nngroup.com); NN/g, "How to Conduct a Heuristic Evaluation" (1994, updated
2023); Nielsen and Landauer, "A mathematical model of the finding of usability problems" (INTERCHI 1993:
3-5 evaluators find about 75% of problems); Steve Krug, "Don't Make Me Think, Revisited" (2014). The
`ux-designer` skill named in the research was not used: its origin could not be verified.

## Contents

1. What a heuristic review is and is not
2. The method
3. The ten heuristics, with what to look for
4. Severity 0-4
5. Writing a finding
6. Red flags

## 1. What a heuristic review is and is not

An expert inspection against known principles: fast, cheap, and good at catching the obvious before
users do. It is not user research: it finds violations, not what users need, and it misses what only a
real user's context reveals. Say so in the review, and suggest a five-user test for a high-stakes flow.
Accessibility conformance is a separate check (`wcag22-aa.md`, `audit.md`); the two overlap and both run.

## 2. The method

1. Name the users and their task in one line each ("a returning customer reorders last month's order on
   a phone"). Heuristics are judged against a task, not in the abstract.
2. Walk the flow twice: once to get the feel, once screen by screen against the ten heuristics, at phone
   width and desktop, with real-looking data (long names, empty lists, errors, slow network).
3. Log each problem once, at the place it occurs, with the heuristic it breaks, a severity, and a fix.
4. For a flow that matters, a second reviewer in a fresh context does the same independently; merge the
   lists and average the severities. One evaluator finds about a third of the problems.
5. Report the top problems first; group duplicates; note what works well so it is kept.

Done when every screen of the flow was walked against the ten heuristics and every finding has a
location, a heuristic, a severity and a fix.

## 3. The ten heuristics, with what to look for

1. **Visibility of system status.** Feedback within 0.1s for a press, a progress indicator past 1s,
   percent or steps past 10s; the current page, step, filter and selection are visible; saved versus
   unsaved state is clear.
2. **Match between the system and the real world.** The user's words and order of things, not internal
   names or ids; familiar conventions (currency, dates, icons with labels).
3. **User control and freedom.** Undo, cancel, back that works (including the browser's), an exit from
   every modal and wizard, no dead ends.
4. **Consistency and standards.** Same word, icon and place for the same thing inside the product
   (internal), and platform conventions outside it (external, Jakob's law): links look like links, the
   logo goes home, primary action in the expected place.
5. **Error prevention.** Constraints and good defaults before messages: disable impossible dates in the
   picker, confirm destructive actions, autosave, warn before leaving unsaved work, accept forgiving input
   formats ("06 12 34 56 78" and "0612345678").
6. **Recognition rather than recall.** Options visible, recent items and suggestions offered, labels on
   icons, instructions where they are needed (not on an earlier screen).
7. **Flexibility and efficiency of use.** Shortcuts for experts that novices can ignore: keyboard
   shortcuts, bulk actions, saved filters, sensible defaults, autofill.
8. **Aesthetic and minimalist design.** Every element competes for attention; remove what does not
   serve the task; the primary action stands out; visual hierarchy follows importance.
9. **Help users recognise, diagnose and recover from errors.** Plain-language errors that say what
   happened and how to fix it, next to the problem (`ux-writing.md` section 4, `forms.md` section 5).
10. **Help and documentation.** Contextual help at the point of need (inline hint, toggletip), searchable,
    task-oriented; consistent place for help on every page (WCAG 3.2.6).

## 4. Severity 0-4

Rate each problem on frequency (how many users meet it), impact (how hard to overcome) and persistence
(once, or every time):

| Severity | Meaning | Action |
|---|---|---|
| 0 | Not a usability problem (disagreement only) | Drop it |
| 1 | Cosmetic | Fix if time allows |
| 2 | Minor: slows or annoys some users | Low priority, ticket it |
| 3 | Major: users fail or make costly errors often | Fix before release |
| 4 | Catastrophe: blocks the task or loses data or money | Fix now; blocks the release |

Any accessibility failure that blocks a keyboard or screen reader user from completing the task is a 4.

## 5. Writing a finding

Each finding carries where it is (screen and element, or `file:line`), what the user experiences, the
heuristic, the severity and the proposed fix. For example:

> Checkout, step 2, "Continue" button (`app/checkout/delivery.tsx:88`): after an invalid postcode, the
> button does nothing and no message appears; on a phone the error is above the fold. Heuristics 1 and 9.
> Severity 3. Fix: show the error next to the field, move focus to it, name the button "Continue to
> payment".

No fixed report template is required; findings ordered by severity, with the top three first, are enough.

## 6. Red flags

- A review with no named user and task.
- Findings without severity, or everything rated 3.
- "Users will figure it out" for a problem on the money path.
- Personal taste reported as a heuristic violation (severity 0 belongs in a footnote at most).
- Testing only the happy path with perfect data on a large screen.
