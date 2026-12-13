# Interaction

Read when a screen has filters, tabs, pagination or forms, updates data, formats dates or money, or
navigates.

Sources: Vercel Web Interface Guidelines (github.com/vercel-labs/web-interface-guidelines, re-read
2026-12-13: state in the URL, optimistic updates, links for navigation, forms behaviour, locale
formatting, touch details); ibelick `baseline-ui` (accessible primitives, `AlertDialog` for destructive
actions, no `useEffect` for render logic, re-read 2026-12-13); MDN `Intl` (checked 2026-12-13); nuqs 2.x
(nuqs.47ng.com, URL state for React, checked 2026-12-13).

## Contents

1. State lives in the URL
2. Navigation
3. Optimistic updates
4. Forms behaviour
5. Formatting with Intl
6. Touch and pointer details
7. Primitives

## 1. State lives in the URL

Filters, search, sort, tabs, pagination, an open detail panel: anything a user would want to share,
refresh or go Back to belongs in the URL (`?status=open&page=2`), not only in component state. Refresh
keeps the view; Back undoes the last filter; a link reproduces the bug. Use the router's search params
or a small library (nuqs for React); debounce text search into the URL. Scroll position survives Back.
Purely ephemeral state (a hover, an open menu) stays local.

## 2. Navigation

- Navigation is a link (`<a href>`, the framework's `Link`): it opens in a new tab, shows its target and
  works without JavaScript. A `<button>` or `<div onClick>` that navigates is a bug.
- Actions are buttons. Anything that looks interactive is interactive (no dead zones), and anything
  interactive looks it.
- `<title>` reflects the current view; warn before leaving with unsaved changes.

## 3. Optimistic updates

For likely-to-succeed, reversible actions (toggle, rename, reorder, like): update the UI at once,
reconcile with the server's answer, and on failure roll back with an error at the place of the change or
offer Undo. Not for payments or irreversible actions: there, show the busy state and wait. Mutations should
answer within about 500ms; slower ones show progress.

## 4. Forms behaviour

- Enter submits when a single text input is the only control; in a `textarea`, Cmd or Ctrl+Enter submits.
- The submit button stays enabled until submission starts, then shows busy; the request carries an
  idempotency key so a double submit does nothing twice.
- Never block typing or paste; validate and show feedback instead. Trim trailing whitespace.
- The right `type`, `inputmode` and `autocomplete` (email, tel, one-time-code); spellcheck off for codes,
  emails and usernames.
- Placeholders show an example ("name@company.com"), never replace the label.
- Labels, error placement, focus on the first error and ARIA states: the `a11y-ux` hub.

## 5. Formatting with Intl

Dates, times, numbers, currencies and lists through `Intl` with the user's locale, never by string
building:

```ts
const fmtMoney = new Intl.NumberFormat(locale, { style: "currency", currency: "EUR" });
fmtMoney.format(cents / 100);                      // "1 234,50 €" in fr-FR
new Intl.DateTimeFormat(locale, { weekday: "short", day: "numeric", month: "short" }).format(d); // "Mon 14 Dec"
new Intl.RelativeTimeFormat(locale, { numeric: "auto" }).format(-1, "day"); // "yesterday"
new Intl.ListFormat(locale).format(["Ana", "Bo", "Cy"]);                    // "Ana, Bo, and Cy"
```

Detect the locale from the user's settings or `Accept-Language` / `navigator.languages`, never from IP.
Keep amounts as integers of the minor unit and format only at display. Render dates on the server and
the client with the same locale and time zone, or hydration mismatches appear.

## 6. Touch and pointer details

- `touch-action: manipulation` on controls (no double-tap zoom delay); never disable zoom.
- Hover effects only under `@media (hover: hover)` so touch devices do not stick in a hover state.
- Drag, swipe and pinch have a click and keyboard alternative; while dragging, disable text selection.
- Tooltips: delay the first in a group, none for the next; never the only place for essential text.
- Keyboard shortcuts shown with the platform's symbols and working on non-QWERTY layouts.

## 7. Primitives

Keyboard and focus behaviour (menus, dialogs, comboboxes, popovers) come from accessible primitives
(Radix, Base UI, React Aria, Headless UI, or the project's library), not hand-written. One primitive
system per interaction surface. Destructive or irreversible actions go through an alert dialog that
names the consequence. Derived values are computed during render, not synced with an effect.
