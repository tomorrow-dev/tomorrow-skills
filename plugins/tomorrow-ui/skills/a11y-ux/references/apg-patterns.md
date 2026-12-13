# APG patterns: the keyboard contract of each widget

Read when building, reviewing or fixing an interactive component: a button, link, dialog, menu, tabs,
combobox, listbox, disclosure, accordion, tooltip, toast, carousel, slider, grid or tree.

Sources: W3C WAI, "ARIA Authoring Practices Guide" (APG), patterns and "Developing a Keyboard Interface"
(www.w3.org/WAI/ARIA/apg/, re-read 2026-12); WAI-ARIA 1.2 (Recommendation 2023-06-06); HTML Living
Standard, the `dialog` element and `inert` (html.spec.whatwg.org, 2026-12); Sarah Higley, "Tooltips in
the time of WCAG 2.1" and "Playing with state" (2019-2020); Scott O'Hara, "Having an open dialog"
(2023); Radix Primitives 1.x and React Aria 3.x documentation (2026-12), as reference implementations.

## Contents

1. Before any widget: pick the element
2. The general contract
3. Dialog (modal)
4. Disclosure and accordion
5. Menu button and menu
6. Tabs
7. Combobox and listbox
8. Tooltip and toggletip
9. Toasts and live regions
10. Carousel, slider, grid, tree
11. A keyboard walk as an end-to-end test
12. Red flags

## 1. Before any widget: pick the element

| You want | Use | Not |
|---|---|---|
| Do something here | `<button type="button">` | `<div onClick>`, `<a href="#">`, `<span role="button">` |
| Go somewhere | `<a href="/path">` | `<button onClick={navigate}>` (no new tab, no copy link, wrong announcement) |
| Show and hide a section | `<details>`/`<summary>` or a button with `aria-expanded` | a clickable heading |
| A modal | `<dialog>` with `showModal()` | a `<div class="modal">` |
| One of a few options | radio group in a `<fieldset>` | a custom listbox |
| On/off | `<input type="checkbox">` or `<button aria-pressed>`, `role="switch"` for settings that apply at once | a styled div |
| Pick from many | `<select>`, or a combobox when filtering is needed | a menu |

A menu (`role="menu"`) is for application commands (Edit, Duplicate, Delete), not site navigation: a nav
dropdown is a disclosure of links. A mature primitive library (Radix, React Aria, Headless UI, Ark,
Angular CDK, Bits UI) implements these contracts; composing it still needs names, focus return targets and
tests.

## 2. The general contract

- **Tab** moves between widgets; **arrow keys** move inside a composite widget (tabs, menu, listbox,
  radio group, grid, toolbar, tree). A composite widget is **one tab stop**.
- Roving tabindex: the active item has `tabindex="0"`, the others `-1`; arrows move focus and the `0`.
  Or `aria-activedescendant` on the container when focus must stay in an input (combobox).
- **Enter** activates links and buttons; **Space** activates buttons, toggles checkboxes, selects in
  listboxes; **Escape** closes the innermost popup and returns focus to what opened it; **Home/End** jump
  to the first and last item.
- Focus is never lost to `<body>`: when the focused element is removed (a deleted row, a closed popup),
  move focus to a logical neighbour or the opener.
- State is announced: `aria-expanded` on the control that opens something, `aria-selected` in tabs and
  listboxes, `aria-checked` in checkboxes and menu item checkboxes, `aria-pressed` on toggle buttons,
  `aria-current="page"` on the current navigation link, `aria-disabled="true"` when a disabled control
  should stay focusable to explain why.
- `aria-controls` is optional and barely supported; never rely on it alone.

## 3. Dialog (modal)

Contract:
1. Opening moves focus into the dialog: the first focusable element, or the least destructive action in a
   confirmation, or the dialog's heading (`tabindex="-1"`) when the content is long.
2. Tab and Shift+Tab cycle inside; the page behind is inert (not focusable, hidden from screen readers).
3. **Escape** closes it, like the close button.
4. Closing **returns focus to the element that opened it** (or to a logical next element if the opener is
   gone, for example after "Delete").
5. `role="dialog"` (or `alertdialog` for an interruption that needs an answer), `aria-modal="true"`,
   `aria-labelledby` pointing at its title, `aria-describedby` for a short message.
6. The close control is a real `<button>` with a name ("Close"), not a `<span>×</span>`.

The native way does 1-3 and the inertness for free:

```html
<button type="button" id="delete-btn" onclick="confirmDel.showModal()">Delete project</button>
<dialog id="confirmDel" aria-labelledby="confirm-title">
  <h2 id="confirm-title">Delete "Website redesign"?</h2>
  <p>Its 14 tasks are deleted with it. You cannot undo this.</p>
  <form method="dialog">
    <button value="cancel" autofocus>Keep project</button>
    <button value="delete">Delete project</button>
  </form>
</dialog>
```

`showModal()` traps focus, makes the rest inert, closes on Escape and, in current browsers (Chrome 116+,
Firefox, Safari 17+), restores focus to the previously focused element on close. When the opener may be
re-rendered (React lists), restore focus yourself in the `close` event. A hand-rolled modal needs all six
points coded: the `inert` attribute on siblings, a focus trap, an Escape handler, and the opener stored
before opening and focused after closing. Scroll locking on `<body>` is cosmetic, not a trap.

Non-modal dialogs (`show()`) do not trap focus and must not be labelled `aria-modal`.

## 4. Disclosure and accordion

- A `<button aria-expanded="false">` before the panel; toggling flips `aria-expanded` and shows the panel.
  Enter and Space toggle. In an accordion each header is a heading containing the button.
- `<details>`/`<summary>` is the native disclosure; style it, keep the `summary`.
- Do not move focus into the panel on open.

## 5. Menu button and menu

- Button: `aria-haspopup="menu"` (or `true`), `aria-expanded`. Enter, Space or Down open and focus the
  first item; Up opens and focuses the last.
- Menu: `role="menu"`, items `role="menuitem"` (or `menuitemcheckbox`, `menuitemradio`), one tab stop.
  Up/Down move, Home/End jump, typing a letter moves to the next item starting with it, Enter activates
  and closes, **Escape closes and returns focus to the button**, Tab closes and moves on.
- Site navigation with submenus is not `role="menu"`: use a list of links with disclosure buttons.

## 6. Tabs

- `role="tablist"` (with a label), `role="tab"` items with `aria-selected` and `aria-controls`,
  `role="tabpanel"` with `aria-labelledby` and `tabindex="0"` if it has no focusable content.
- Only the selected tab is in the tab order. Left/Right move between tabs (Up/Down when vertical,
  `aria-orientation="vertical"`), Home/End jump. Automatic activation (panel follows focus) when panels are
  instant; manual (Enter or Space) when loading a panel is slow.
- Tabs that change the URL are navigation links, not tabs.

## 7. Combobox and listbox

- Combobox: an `<input role="combobox">` with `aria-expanded`, `aria-controls` (the listbox),
  `aria-autocomplete="list"` and `aria-activedescendant` pointing at the highlighted option; focus stays
  in the input. Down opens and moves through options, Up moves back, Enter selects and closes, Escape
  closes (a second Escape may clear), Alt+Down opens without moving.
- Listbox: `role="listbox"`, `role="option"` with `aria-selected`; one tab stop; Up/Down, Home/End,
  type-ahead; multi-select with Space and Shift+arrows, `aria-multiselectable="true"`.
- Announce the result count in a polite live region ("5 suggestions"). Never steal focus to the list.
- Prefer a native `<select>` or `<datalist>` when no filtering or rich option is needed.

## 8. Tooltip and toggletip

- Tooltip: shows on hover **and** on keyboard focus, hides on Escape (1.4.13), stays while the pointer
  is over it; the trigger references it with `aria-describedby`. It holds a short description, never
  the only name of an icon button and never interactive content.
- Toggletip ("i" or "?" button): a button that shows a message in a live region on click; content may be
  longer. On touch, tooltips do not exist: put essential information in the page.

## 9. Toasts and live regions

- Put an empty `role="status"` (polite) container in the page at load; write the message into it. A region
  inserted together with its text is often not announced.
- `role="alert"` (assertive) only for errors that need action now; it interrupts.
- Toasts do not take focus. They stay at least 5 seconds plus reading time, pause on hover and focus, can
  be dismissed, and never hold the only copy of an action ("Undo" is also reachable elsewhere, or the toast
  stays until dismissed). No time limit on content the user must act on (2.2.1).
- Loading: `aria-busy="true"` on the region being replaced; announce completion ("Results updated, 12
  orders") rather than every spinner.

## 10. Carousel, slider, grid, tree

- **Carousel**: a pause button first in the tab order when it auto-rotates (2.2.2), previous and next
  buttons with names, slides as groups labelled "3 of 5", rotation stops on focus or hover. Prefer no
  auto-rotation.
- **Slider**: `<input type="range">` when possible; else `role="slider"` with `aria-valuemin`,
  `aria-valuemax`, `aria-valuenow`, `aria-valuetext` ("40 to 60 EUR"); arrows step, Page Up/Down jump,
  Home/End. Dragging the thumb needs the keyboard and a single-pointer alternative (2.5.7).
- **Grid** (interactive table, spreadsheet, calendar): one tab stop, arrows move between cells, Enter or
  F2 edits. A plain data table is a `<table>`, not a grid.
- **Tree**: one tab stop, Up/Down move, Right expands or goes to the first child, Left collapses or goes to
  the parent, `aria-expanded` on parents, `aria-level`/`aria-setsize`/`aria-posinset` when lazily loaded.
- **Drag and drop** (sortable lists, kanban): a "Move" button or menu with "Move up", "Move down", "Move
  to column…", and an announcement of the new position (2.5.7).

## 11. A keyboard walk as an end-to-end test

Automated tools cannot check focus return or a trap; a short end-to-end test can, and it keeps the fix:

```ts
// Playwright 1.5x (2026-12)
test('delete dialog returns focus to its opener', async ({ page }) => {
  await page.goto('/projects');
  const opener = page.getByRole('button', { name: 'Delete project' });
  await opener.focus();
  await page.keyboard.press('Enter');
  const dialog = page.getByRole('dialog', { name: /delete/i });
  await expect(dialog).toBeVisible();
  await expect(dialog.getByRole('button', { name: 'Keep project' })).toBeFocused();
  await page.keyboard.press('Shift+Tab');
  await page.keyboard.press('Shift+Tab');
  await expect(dialog.locator(':focus')).toHaveCount(1); // focus stayed inside
  await page.keyboard.press('Escape');
  await expect(dialog).toBeHidden();
  await expect(opener).toBeFocused();
});
```

Write it red first (`testing`); it fails on the modal that only toggles `hidden`.

## 12. Red flags

- `onClick` on a `div`, `span`, `li`, `img` or `tr` without a native control inside.
- `tabindex` greater than 0; `tabindex="0"` on non-interactive text "for screen readers".
- `outline: none` or `outline: 0` without a `:focus-visible` replacement.
- `role="button"` without key handlers; `role="menu"` on site navigation; `role="dialog"` without a name.
- A modal that toggles `hidden`/`display` only: no focus move, no trap, no Escape, no return.
- `aria-hidden="true"` on a container that holds the focused element.
- `aria-label` that differs from the visible label (2.5.3), or on a `div` with no role (ignored).
- Icon-only buttons with no name; a close "×" that is a `span`.
- Hover-only menus and tooltips; content that appears on focus and cannot be dismissed.
