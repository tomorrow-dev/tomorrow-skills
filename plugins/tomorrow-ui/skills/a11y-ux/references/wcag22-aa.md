# WCAG 2.2 level AA, for builders

Read when you need a success criterion, its level, a number (contrast, target size, reflow width), the
additions of 2.2, or the legal frame of a project.

Sources: W3C, "Web Content Accessibility Guidelines (WCAG) 2.2", Recommendation 2023-10-05, updated
2024-12-12 (www.w3.org/TR/WCAG22/, re-read 2026-12); W3C "Understanding WCAG 2.2" and "What's New in
WCAG 2.2" (www.w3.org/WAI/standards-guidelines/wcag/new-in-22/); W3C "Using ARIA", the five rules
(www.w3.org/TR/using-aria/); WAI-ARIA 1.2 Recommendation 2023-06-06; Directive (EU) 2019/882 (European
Accessibility Act, applies from 2025-06-28) and EN 301 549 v3.2.1 (2021-03); RGAA 4.1.2 (France,
2023-03, mapped to WCAG 2.1 AA); addyosmani/agent-skills `accessibility-engineering` (read 2026-12).

## Contents

1. Conformance and what AA means
2. Native HTML first: the rules of ARIA
3. Perceivable
4. Operable
5. Understandable
6. Robust
7. What 2.2 added and removed
8. Beyond the letter: forced colors, reduced motion, zoom
9. The legal frame

## 1. Conformance and what AA means

WCAG has three levels; A and AA together are the bar every law below cites. A page conforms only when
every A and AA criterion holds for the whole page and for each complete process (a checkout conforms only
if every step does). "Partially accessible" is not a level. AAA criteria are good practice where cheap
(2.4.13 focus appearance, 2.5.5 44px targets, 2.3.3 animation from interactions), never the bar.

## 2. Native HTML first: the rules of ARIA

1. Use the native element when one exists: `<button>`, `<a href>`, `<input type="checkbox">`, `<select>`,
   `<dialog>`, `<details>`, `<nav>`, `<main>`, headings, lists, `<table>` with `<th scope>`.
2. Do not change native semantics (`<h2 role="tab">`); wrap instead.
3. Every interactive ARIA control is keyboard-operable: a `role="button"` needs `tabindex="0"`, Enter and
   Space handlers, and a disabled state.
4. Never `role="presentation"` or `aria-hidden="true"` on a focusable element.
5. Every interactive element has an accessible name.

No ARIA is better than bad ARIA: pages with ARIA average more detected errors than pages without (WebAIM
Million, 2024 and 2025 editions). A wrong `role` promises behaviour that is not there.

## 3. Perceivable

| SC | Level | What to do |
|---|---|---|
| 1.1.1 Non-text content | A | `alt` says the image's purpose; `alt=""` when decorative; icon buttons get a name; charts get a text summary or table. |
| 1.2.1-1.2.5 Time-based media | A/AA | Captions for video with sound, transcript for audio-only, audio description (or a text alternative) for video. |
| 1.3.1 Info and relationships | A | Structure in markup: headings in order, lists, `<label for>`, `<fieldset>`/`<legend>` for groups, table headers. |
| 1.3.2 Meaningful sequence | A | DOM order equals reading order; CSS `order` and absolute positioning do not reorder meaning. |
| 1.3.3 Sensory characteristics | A | Not "the round button on the right": name it. |
| 1.3.4 Orientation | AA | No lock to portrait or landscape. |
| 1.3.5 Identify input purpose | AA | `autocomplete` tokens on personal-data fields (`email`, `given-name`, `tel`, `street-address`, `cc-number`). |
| 1.4.1 Use of colour | A | Colour plus text, icon or underline: links in body text are underlined, errors have an icon and words. |
| 1.4.3 Contrast (minimum) | AA | Text 4.5:1; large text (24px, or 18.66px bold) 3:1. Placeholder and disabled-looking active text count. |
| 1.4.4 Resize text | AA | 200% text zoom without loss: sizes in `rem`, no fixed heights on text boxes. |
| 1.4.5 Images of text | AA | Real text, not pictures of it (logos excepted). |
| 1.4.10 Reflow | AA | 320 CSS px wide (1280px at 400%) with no two-dimensional scroll, except maps, tables, code. |
| 1.4.11 Non-text contrast | AA | 3:1 for UI component boundaries, focus indicators, icons that carry meaning, chart parts, against what is next to them. |
| 1.4.12 Text spacing | AA | Survives line height 1.5, paragraph spacing 2x, letter spacing 0.12em, word spacing 0.16em: no clipped text. |
| 1.4.13 Content on hover or focus | AA | Tooltips and popovers are dismissible (Escape) without moving the pointer, hoverable, and persistent. |

Contrast is measured on the rendered colours, including opacity and the background image under the text.
Check the hover, focus, visited, disabled-looking and dark-theme states, not only the default.

## 4. Operable

| SC | Level | What to do |
|---|---|---|
| 2.1.1 Keyboard | A | Every function by keyboard, no timing per keystroke. |
| 2.1.2 No keyboard trap | A | Focus can always leave; a modal's trap ends on Escape or close. |
| 2.1.4 Character key shortcuts | A | Single-key shortcuts can be turned off or remapped, or fire only on focus. |
| 2.2.1 Timing adjustable | A | Session timeouts warn and allow at least 20s to extend. |
| 2.2.2 Pause, stop, hide | A | Moving, blinking or auto-updating content over 5s has a pause control (carousels). |
| 2.3.1 Three flashes | A | Nothing flashes more than three times a second. |
| 2.4.1 Bypass blocks | A | A skip link to `<main>`, and landmarks. |
| 2.4.2 Page titled | A | A unique `<title>` per page and per route in single-page apps: "Billing - Settings - Acme". |
| 2.4.3 Focus order | A | Tab order follows meaning; no positive `tabindex`. |
| 2.4.4 Link purpose (in context) | A | The link text with its sentence says where it goes. |
| 2.4.5 Multiple ways | AA | Search, sitemap or navigation, beyond one path. |
| 2.4.6 Headings and labels | AA | Headings and labels describe their content. |
| 2.4.7 Focus visible | AA | A visible focus indicator on everything focusable; never `outline: none` without a replacement. Use `:focus-visible`. |
| 2.4.11 Focus not obscured (minimum) | AA, new | The focused element is not entirely hidden by sticky headers, cookie banners or chat widgets: `scroll-padding-top` equal to the sticky header. |
| 2.5.1 Pointer gestures | A | Pinch, swipe and multi-point gestures have a single-pointer alternative (buttons). |
| 2.5.2 Pointer cancellation | A | Act on up-event (`click`), not `mousedown`, so a slip can be dragged off. |
| 2.5.3 Label in name | A | The accessible name contains the visible label, starting with it: a "Search" button is not `aria-label="Find products"`. |
| 2.5.4 Motion actuation | A | Shake or tilt features have a button and can be turned off. |
| 2.5.7 Dragging movements | AA, new | Every drag (sortable list, slider, map pan, kanban) has a single-pointer alternative: up/down buttons, a "Move to" menu, clicking a position. |
| 2.5.8 Target size (minimum) | AA, new | Targets at least 24 by 24 CSS px, or spaced so a 24px circle on each does not overlap another; inline links in text are exempt. Aim for 44px on touch (2.5.5, AAA, and platform guidelines). |

## 5. Understandable

| SC | Level | What to do |
|---|---|---|
| 3.1.1 Language of page | A | `<html lang="en">`, the real language. |
| 3.1.2 Language of parts | AA | `lang` on passages in another language. |
| 3.2.1 On focus / 3.2.2 On input | A | Focusing or changing a field does not submit, navigate or open a window unannounced; a `<select>` that navigates on change fails. |
| 3.2.3 Consistent navigation / 3.2.4 Consistent identification | AA | Same navigation in the same order; same function, same name and icon. |
| 3.2.6 Consistent help | A, new | Help (contact, chat, FAQ link) sits in the same relative place on every page that has it. |
| 3.3.1 Error identification | A | The field in error is identified and the error described in text. |
| 3.3.2 Labels or instructions | A | Labels and format hints before input ("DD/MM/YYYY"), required fields marked in text. |
| 3.3.3 Error suggestion | AA | Say how to fix it when you know ("Enter a date after today"). |
| 3.3.4 Error prevention (legal, financial, data) | AA | Reversible, checked, or confirmed before submit. |
| 3.3.7 Redundant entry | A, new | Do not ask again in the same process for what the user already gave: prefill or offer "same as shipping". |
| 3.3.8 Accessible authentication (minimum) | AA, new | No cognitive test to sign in (remember a password, solve a puzzle, transcribe) unless an alternative exists: allow paste and password managers, offer passkeys, magic links, or a CAPTCHA that recognises objects. |

## 6. Robust

| SC | Level | What to do |
|---|---|---|
| 4.1.2 Name, role, value | A | Custom controls expose name, role, state and value, and update them: `aria-expanded`, `aria-checked`, `aria-selected`, `aria-valuenow`. |
| 4.1.3 Status messages | AA | Messages that do not take focus (saved, 3 results, error count) are in a live region: `role="status"`, `role="alert"` or `aria-live`, present in the DOM before the text changes. |

## 7. What 2.2 added and removed

Added at A/AA: 2.4.11, 2.5.7, 2.5.8, 3.2.6, 3.3.7, 3.3.8 (above). Added at AAA: 2.4.12 focus not obscured
(enhanced), 2.4.13 focus appearance (2px outline, 3:1 against unfocused), 3.3.9 accessible authentication
(enhanced). Removed: 4.1.1 Parsing (obsolete; duplicate ids still break `aria-labelledby` and labels, so
keep ids unique). WCAG 2.2 is backward compatible: a 2.2 AA page conforms to 2.1 AA.

## 8. Beyond the letter: forced colors, reduced motion, zoom

- **Forced colors** (Windows contrast themes): backgrounds and box shadows vanish, so a focus ring made of
  `box-shadow` disappears. Use `outline` (a transparent one shows in forced colors), keep borders on
  buttons and inputs, use `currentColor` in SVG icons, and check with DevTools' "Emulate CSS
  forced-colors: active". Fix with `@media (forced-colors: active)` and system colours (`CanvasText`,
  `Highlight`), never `forced-color-adjust: none` on whole components.
- **Reduced motion**: under `@media (prefers-reduced-motion: reduce)`, replace parallax, large slides and
  auto-play with a fade or nothing. Vestibular disorders make motion physically sickening.
- **Zoom and reflow**: test at 200% browser zoom on a 1280px window and at 320px width: no clipped text,
  no horizontal scroll, sticky elements that do not eat the screen.
- **Touch**: hover-only content has a tap or focus alternative.

## 9. The legal frame

- **EU**: the European Accessibility Act applies to new products and services since 2025-06-28 (e-commerce,
  banking, transport, e-books, telecoms), through EN 301 549, which embeds WCAG 2.1 AA; public sector
  sites under Directive 2016/2102. Microenterprises offering services are exempt.
- **France**: RGAA 4.1.2 (WCAG 2.1 AA with French test methods); an accessibility statement and a
  multi-year plan are mandatory for those in scope.
- **US**: ADA Title II rule (2024-04) requires WCAG 2.1 AA for state and local governments; Section 508
  for federal agencies; Title III lawsuits cite WCAG 2.x AA.
- **UK**: Public Sector Bodies Accessibility Regulations 2018, WCAG 2.2 AA since 2024-10.

Meeting WCAG 2.2 AA covers 2.1 AA, so it satisfies each of these. This is engineering guidance, not
legal advice.
