# Interfaces: the detail

Read with the `design` skill before building or reviewing a screen.

## The counter-example

A ticket asked for a "calm, clean art direction". It shipped a page of the browser's own controls: a date
input showing `mm/dd/yyyy`, a grey `select`, bare radios inside a fieldset with its default border, all
in one column with the same weight everywhere, no component of the project, and criteria that only said
"contrast AA". Every test passed. Nobody would call it designed. "Calm and clean" is a direction to
execute with care, not permission to leave the defaults.

## Direction

- Ground it in the subject: a booking tool for tired parents and a trading dashboard do not share a
  palette, a density or a type scale.
- Tokens, in one file: four to six named colors (background, surface, text, muted, accent, danger) each
  with its dark value; one or two typefaces with roles and a type scale; a spacing scale (4 or 8 based);
  radii and shadows by level of hierarchy, not one radius on everything.
- One motif carries the identity (a type treatment, a shape, a colour use). Everything else stays quiet.
- Generic defaults to avoid unless the brief asks for them: cream background with serif and terracotta
  accent; near-black with one acid accent; identical rounded cards with the same soft shadow; gradient
  washes as decoration; an all-caps eyebrow above every heading; one word of a headline in another
  colour; `01 / 02 / 03` on content that is not a sequence; fade-up on every section.

## Components

- **Native controls.** Never visible raw. `select`, date, time, checkbox, radio, file, range, number
  spinners and `fieldset`/`legend` get the tokens (`appearance: none` and a drawn control, the native
  element kept for accessibility), or are replaced by a component: listbox or combobox, date picker,
  segmented control or radio cards, switch, drop zone, slider. A replacement keeps the native semantics
  or the matching ARIA pattern, keyboard and focus included.
- **Buttons.** Primary (one per view, the main action), secondary, ghost; destructive when needed. Each
  has hover, focus-visible, active, disabled and busy states, and a consistent height on the scale.
- **Fields.** Label above or beside, never only a placeholder; help text; states default, hover, focus,
  filled, invalid with its message, disabled, read-only. Inputs share height, radius and padding with
  buttons.
- **Tabs and segmented controls.** The selected one obvious without colour alone; arrow keys move.
- **Lists and rows.** Aligned columns, a clear primary line and a muted secondary, hover and selected
  states, the row's actions where the eye ends.
- **States.** Every view that loads data has: empty (says what to do next, with the action), loading
  (skeleton in the final shape, not a lone spinner on a blank page), error (what happened, how to retry),
  and the partial case (one item, a thousand, a very long name).

## Layout

- A grid with a fixed content width; alignment on its lines, not on whatever each block happens to do.
- Hierarchy: one thing read first (size, weight, position), then the groups. Group by proximity, separate
  by space before borders.
- Rhythm: every gap is a token of the spacing scale; related things closer than unrelated ones.
- Reading width under about 75 characters; forms rarely wider than 640 px on desktop, but laid out (two
  columns for short related fields) rather than one endless column.
- 360 px: no horizontal scroll, touch targets of 44 px, nothing truncated that matters. Desktop: the
  space is used (sidebar, two panes, summary next to the form), not a phone layout centred on a wide page.
- Dark: designed, not inverted. Surfaces step lighter as they rise, the accent re-tuned, no pure white
  text on pure black, every element checked (borders, shadows, focus rings, images).
- Quality floor without saying so: visible keyboard focus, reduced motion respected, contrast AA.

## The scoring grid

Score each criterion out of 5 on the four shots (1440 and 360, light and dark): 5 a designer would sign
it, 4 good with a nit, 3 visibly off, 2 or less broken. Under 4 is a fix. Write the scores as a short
list with one line of reason per criterion; the fresh-eyes judge uses the same grid.

1. **Hierarchy.** One thing reads first, the rest in the order that matters.
2. **Alignment.** Everything sits on the grid's lines, edges shared between blocks.
3. **Spacing.** Every gap from the scale; related things closer than unrelated ones.
4. **Contrast.** Text at AA, and enough difference between levels to see the structure.
5. **Consistency.** Same component, same look everywhere: heights, radii, colours, type.
6. **States.** Empty, loading, error, hover, focus, disabled: designed and reachable.
7. **Raw native.** No browser-default control visible anywhere, in either theme (any one caps it at 2).
8. **Density.** Right for the use: no wall of controls, no lone field floating in white space.
9. **Mobile.** At 360 px: no overflow, targets of 44 px, the main action reachable.
10. **Dark.** Designed, every element themed, nothing left light or invisible.

Then remove one thing that does not serve the brief.

## Taking the shots

The need is one: a screenshot of a URL at a width and a colour scheme. Any tool that does it will do.

- **The host's own browser tool**, when the harness declares one (tmrw will): use it first.
- **Playwright MCP**: `browser_resize` to 1440x900 or 360x800, `browser_emulate_media` with
  `colorScheme: dark|light`, `browser_navigate` to the URL, `browser_take_screenshot` (full page).
- **Chrome DevTools MCP**: `emulate` (or `resize_page`) to the size and the `prefers-color-scheme`
  feature, `navigate_page`, `take_screenshot` with full page.
- **Playwright CLI**: `npx playwright screenshot --viewport-size 1440,900 --color-scheme dark --full-page <url> 1440-dark.png`.
- **tomorrow-skills**: `tomorrow-skills shots <url> --full-page` takes 360, 768 and 1440 in both themes.

No tool available: do not declare the work done, and say on the ticket that the visual proof is missing
and why.

## The judge's dossier

One folder or ticket comment with: the four shots named `<width>-<theme>.png`, the ticket's criteria, the
direction sentence, the validated mockup or two reference screens of the project, and this grid. Nothing
else: no diff, no self-scores, no explanation of intent beyond the direction. The judge returns ten
scores with a reason each and the fixes it would make first.
