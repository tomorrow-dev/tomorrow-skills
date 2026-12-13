# States

Read when a view loads data, when a control can be busy or disabled, or when reviewing a screen that
only shows its happy path.

Sources: the former Tomorrow Skills `design` skill (states as a scoring criterion, the "list that loads"
example); Vercel Web Interface Guidelines (skeletons mirror final content, show-delay 150-300ms and
minimum 300-500ms, loading buttons keep their label, every screen offers a next step, empty, sparse,
dense and error states, re-read 2026-12-13); ibelick `baseline-ui` (structural skeletons, errors next to
the action, empty states with one next action, re-read 2026-12-13); Emil Kowalski `break-ui` (worst-case
data, re-read 2026-12-13); Anthropic `frontend-design` 1.1.1 (empty states as invitations to act).

## Contents

1. The state inventory
2. Empty
3. Loading
4. Error
5. Partial and extreme content
6. Control states
7. Showing every state

## 1. The state inventory

For each view that reads data, list: empty (first use, and no results for a filter), loading (first load
and refresh), error (network, server, permission, not found), partial (one item, many, a very long name,
missing optional fields), success after an action, and offline when the product works offline. For each
control: rest, hover, focus-visible, active, disabled, busy, and selected or invalid where they apply.
A state nobody designed is designed by the browser, badly.

## 2. Empty

- Says what this place is for and what to do next, with the action: "No invoices yet. Create your first
  one; it takes a minute." and a primary button. Not "No data".
- First-use empty differs from no-results: "No results for 'acme'. Clear the filter." offers the way back.
- An illustration is optional and small; the action is not.

## 3. Loading

- A skeleton in the final shape and size (rows where rows will be, the same heights), so nothing jumps
  when content arrives. Not a lone spinner centred on a blank page.
- Show-delay about 150-300ms (fast responses never flash a skeleton) and, once shown, a minimum of about
  300-500ms (no flicker).
- Refreshing existing content keeps it visible with a quiet indicator; do not blank the page.
- A button that starts work shows a spinner and keeps its label ("Saving…"), with `aria-busy` and
  disabled while in flight; the page stays usable.
- Reserve space for images and embeds (explicit dimensions or `aspect-ratio`) so layout does not shift.
- Long operations show progress and what happens if the user leaves.
- Skeleton shimmer stops under reduced motion ([motion](motion.md)).

## 4. Error

- Says what happened in plain words, whether data is safe, and how to recover, with the action: "The
  invoices did not load. Your data is safe. Try again." and a retry button.
- At the place of the failure: a field error under the field, a failed row on the row, a failed page as
  the page. Not a toast for something the user must fix.
- No raw error codes or stack traces; keep a reference id the user can give support.
- Permission and not-found states say who to ask or where to go.
- Error copy and form error behaviour in depth (focus on the first error, `aria-invalid`) are in the
  `a11y-ux` hub.

## 5. Partial and extreme content

Test with worst-case data before calling a layout done:

- One item and a thousand (virtualise long lists, or `content-visibility: auto`).
- A 60-character name, a German compound word, a URL with no spaces, an empty optional field, a number
  with seven digits, a right-to-left string.
- Missing images and avatars (a designed fallback, not a broken icon).
- Long content wraps or truncates on purpose ([typography](typography.md)); nothing overlaps.

## 6. Control states

- Hover: a step on the colour scale; no layout shift. Not the only cue (touch has no hover).
- Focus-visible: a clear ring from the tokens, offset from the control, never removed without a
  replacement (`:focus-visible`, not `:focus`).
- Active (pressed): a slight scale (0.97-0.98) or a darker step, within 100ms.
- Disabled: reduced contrast and `cursor: not-allowed`, plus the reason nearby when it is not obvious.
  Do not pre-disable a submit button: let the user submit and show what is missing.
- Selected: obvious without colour alone (a check, weight, a border).
- Destructive: confirmed in a dialog that names what will be lost, or undoable for a few seconds.

## 7. Showing every state

Each state must be reachable on demand for screenshots and review: a story per state (Storybook,
Ladle, Histoire), a dev-only query parameter (`?state=empty`), mocked responses in the end-to-end test,
or network throttling and offline mode in the browser. Screenshot the empty, loading and error states as
well as the happy path ([browser](browser.md)).
