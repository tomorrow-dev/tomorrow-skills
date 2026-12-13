---
name: a11y-ux
description: Make an interface usable by everyone and its words clear - WCAG 2.2 AA, native HTML before ARIA, the APG keyboard contract for dialogs, menus, tabs, comboboxes and toasts, accessible forms and error messages, UX writing (labels, errors, empty states, link text), a Nielsen heuristic review with severity 0-4, and a pinned axe plus pa11y audit. Use when building or changing a form, an input, a button, a dialog or modal, a menu, tabs, a combobox, a toast or any interactive component (*.tsx, *.jsx, *.vue, *.svelte, *.html with onClick, role=, aria-, <form>, <input>, <dialog>), when writing or reviewing interface copy, and on "accessibilité", "a11y", "WCAG", "RGAA", "screen reader", "lecteur d'écran", "navigation clavier", "contraste", "focus", "UX review", "heuristic review". Not for visual design, tokens, layout or screenshots (frontend-ui), marketing or landing copy (gtm), end-to-end test setup (testing), page speed (perf), or documentation prose (docs).
invocation: auto
stacks: [nextjs]
---

# Accessibility and UX

About one person in six lives with a significant disability (WHO, 2023), and everyone is sometimes one-handed, in sunlight, on a
slow phone or in a hurry. An interface that only works with a mouse and good eyes is broken for them, and in
the EU and many other places it is also unlawful (European Accessibility Act, in force since 2025-06-28).
The bar is **WCAG 2.2 level AA**. Automated tools catch a third to a half of the failures; the keyboard and
a careful read find most of the rest.

## Build it right

1. **Native HTML before ARIA.** A `<button>` is focusable, fires on Enter and Space and says "button" for
   free; a `<div onClick>` does none of that. Going somewhere is a link (`<a href>`: new tab, copy link
   and history work); doing something is a button. ARIA changes what is announced, never what happens:
   `role="button"` plus `tabindex` on a div is a patch, not a fix. Reach for a role only when no element
   exists, then honour its whole keyboard contract. Done when every
   interactive element is a native control or a role with its APG pattern.
   [apg-patterns](references/apg-patterns.md).
2. **Every control has a name, a role and a state** a screen reader can read: a visible `<label>`, text
   content, or `aria-label` as a last resort for icon buttons; `aria-expanded`, `aria-pressed`,
   `aria-current`, `aria-invalid` kept in sync with the UI. Images: `alt` that says what the image is
   for, `alt=""` when decorative. The page has `<html lang>` and a unique `<title>`.
3. **Keyboard.** Everything works with Tab, Shift+Tab, Enter, Space, Escape and the arrows; focus order
   follows reading order; no trap; focus always visible and never hidden under a sticky header (2.4.11).
   Dialogs move focus in, trap it, close on Escape and **return focus to the opener**. Composite widgets
   (tabs, menus, listboxes, grids) use one tab stop and the arrows. Done when you walked the change with
   the keyboard alone, or marked that walk manual.
4. **Perceivable.** Text contrast 4.5:1, large text and UI parts (borders, icons, focus ring) 3:1; colour
   never the only signal; reflow at 320 CSS px and 200% zoom without horizontal scroll; usable in
   forced-colors mode; motion respects `prefers-reduced-motion`. Targets at least 24 by 24 CSS px (44 on
   touch). [wcag22-aa](references/wcag22-aa.md).
5. **Live changes are announced:** toasts and async results in a `role="status"` (or `aria-live`)
   region that exists before the message arrives; errors that need action in `role="alert"`.

## Forms

Labels outside the field (placeholders vanish), `autocomplete` on personal data, `type`/`inputmode` that
bring the right keyboard, input text at 16px or more, paste allowed, submit never disabled up front. On
error: the message next to the field, linked with `aria-describedby`, the field marked `aria-invalid`,
focus on the first error (or an error summary for long forms), and the user's input kept. Do not ask twice
for what you already know (3.3.7); no puzzle or memory test to sign in (3.3.8).
[forms](references/forms.md).

## Words

A label says what happens, verb and object: "Save changes", "Delete project", "Keep project", not "OK",
"Yes" or "Submit". An error says what went wrong and how to fix it ("Enter a date in the future"), in the
user's words, never blaming them, with a way out ("Try again"). Links make sense out of context; no
"click here". Empty states say what goes there and how to add the first one. Same thing, same word,
everywhere. [ux-writing](references/ux-writing.md).

## Prove it

1. **Audit:** `scripts/audit-a11y.sh <url-or-html>...` runs pinned axe and pa11y and keeps both JSON
   reports. Done means **0 Critical and 0 Serious**; Moderate and Minor are triaged, fixed or ticketed.
   A missing report is a failure, not a pass. [audit](references/audit.md).
2. **Manual:** keyboard walk, 200% zoom and 320px reflow, forced colors, a screen reader pass on the
   changed flow. What you did not test is written down as **manual, untested**, never as verified.
3. **Heuristic review** of a screen or flow: Nielsen's ten heuristics, each finding with a severity 0-4,
   where it is and the fix. [heuristics-nielsen](references/heuristics-nielsen.md).

## Stacks

Next.js and React (`references/stack-nextjs.md`, section "Accessibility"): `<html lang>`, one
`metadata.title` per route, focus after client navigation, `next/image` `alt`, Server Action errors with
`useActionState`, `eslint-plugin-jsx-a11y`, `@axe-core/playwright` in end-to-end tests.

## Where to read more

| Situation | Read |
|---|---|
| A success criterion, its level, contrast, targets, reflow, the 2.2 additions | [wcag22-aa](references/wcag22-aa.md) |
| A dialog, menu, tabs, combobox, disclosure, toast, carousel, grid; keyboard contract | [apg-patterns](references/apg-patterns.md) |
| Labels, validation, error messages, autocomplete, multi-step forms, authentication | [forms](references/forms.md) |
| Button labels, errors, empty states, confirmations, tone, link text | [ux-writing](references/ux-writing.md) |
| "Review this screen", usability, severity ratings | [heuristics-nielsen](references/heuristics-nielsen.md) |
| Running the audit, reading axe and pa11y, triage, manual and screen-reader passes | [audit](references/audit.md) |
| "axe is green, ship it", "we'll add a11y later", "aria-label everywhere" | [rationalisations](references/rationalisations.md) |

**No "done" without proof**: the audit ran after the last edit with 0 Critical and 0 Serious, and every
line of [checklist.md](checklist.md) holds or is marked manual. Domain map: [coverage](references/coverage.md).
