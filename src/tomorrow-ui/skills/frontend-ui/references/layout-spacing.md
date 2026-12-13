# Layout and spacing

Read when laying out a page, when a screen looks loose, cramped or misaligned, when something overflows
on a phone, or when layers fight (z-index).

Sources: the former Tomorrow Skills `design` skill (`interfaces.md`, layout and density); Vercel Web
Interface Guidelines (optical alignment, safe areas, scrollbars, concentric radii, layered shadows,
re-read 2026-12-13); ibelick `baseline-ui` (`h-dvh`, fixed z-index scale, `size-*`, re-read
2026-12-13); Anthropic `frontend-design` 1.1.1 (one focal point, the SaaS-card kit, re-read 2026-12-13);
*Refactoring UI* (Wathan and Schoger, 2018, ideas rewritten: spacing by proximity, de-emphasise rather
than emphasise); MDN viewport units `dvh` (baseline 2023, checked 2026-12-13).

## Contents

1. Grid and content width
2. Hierarchy and grouping
3. The spacing scale
4. Responsive, from 360 to wide
5. Viewport height and safe areas
6. Layers: the z-index scale
7. Radii, borders, shadows
8. Density, cards and rows
9. Optical details

## 1. Grid and content width

- A fixed content width (for example 1200px for apps, 720px for reading) and columns on it; blocks align
  on the grid's lines, sharing edges, not on whatever each block's padding happens to do.
- Text under about 75 characters wide; forms rarely wider than 640px, laid out (two columns for short
  related fields such as first and last name) rather than one endless column.
- Flex and grid with intrinsic sizing (`minmax()`, `auto-fit`, `clamp()`) over JavaScript measurement.
  `min-width: 0` on flex and grid children that hold long text, so they can shrink.

## 2. Hierarchy and grouping

- One thing reads first (size, weight, position, colour), then the groups, then the details. Squint at
  the screenshot: what you see first is what the page says first.
- Group by proximity; separate with space before borders, borders before backgrounds. Related things
  closer than unrelated ones: a label sits nearer its field than the previous field.
- De-emphasise the secondary (muted colour, smaller) rather than shouting the primary.
- The main action where the eye ends a group; one primary button per view.

## 3. The spacing scale

- 4- or 8-based steps (4, 8, 12, 16, 24, 32, 48, 64, 96) as tokens; every gap and padding is one of them.
  Tailwind's default scale is that scale: keep it unless the project defined another.
- Inside a component, smaller steps; between sections, larger ones; the jump between levels should be
  visible (16 inside a card, 48 between sections, not 16 and 20).
- Control height from the scale too (36, 40 or 44), shared by inputs and buttons on the same row.

## 4. Responsive, from 360 to wide

- Mobile first; check 360 (small Android), 768 (tablet), 1440 (desktop) and a wide screen (zoom out to
  50% to simulate one). No horizontal scroll at any width: `scripts/ui-check.sh` reports it.
- Desktop uses its space: a sidebar, two panes, the summary next to the form, not a phone layout centred
  on a wide page. Phone stacks with the main action reachable by the thumb.
- Touch targets at least 44px on phones (24px minimum anywhere, WCAG 2.5.8); expand the hit area with
  padding or a pseudo-element when the visual is smaller.
- Container queries (`@container`) for components that live in different widths (a card in a sidebar and
  in the main column).
- Tables on phones: horizontal scroll inside the table's own container (with a visible cue), or a
  stacked row layout; never the whole page scrolling sideways.

## 5. Viewport height and safe areas

- `h-dvh` / `100dvh` (or `svh` for the smallest), never `h-screen` / `100vh` for full-height mobile
  layouts: `100vh` ignores the browser's toolbars and hides the bottom of the page.
- Fixed headers, footers and bottom bars respect `env(safe-area-inset-*)` with `viewport-fit=cover`.
- `overscroll-behavior: contain` in modals, drawers and scrolling panels so the page behind does not
  scroll; `scroll-margin-top` on anchored headings under a sticky header.

## 6. Layers: the z-index scale

A fixed scale as tokens, named by role: base 0, dropdown 10, sticky 20, overlay 30, modal 40, popover 50,
toast 60, tooltip 70. No arbitrary `z-[9999]`: the next one will need 10000. Prefer stacking contexts
(`isolation: isolate` on a component) and portals for overlays. `scripts/slop-lint.sh` reports
`magic-z-index`.

## 7. Radii, borders, shadows

- Radii by level, not one value everywhere: controls smaller than cards, cards smaller than dialogs; a
  child's radius is the parent's minus the padding between them (concentric corners).
- Borders tinted toward the background hue, or semi-transparent, so they work in both themes.
- Shadows by elevation, layered (a tight one for the edge, a soft one for the lift), tinted, not pure
  black; in dark mode, elevation comes from lighter surfaces more than from shadows.
- Use the scale's shadows (`shadow-sm` to `shadow-lg`) unless the plan defines its own.

## 8. Density, cards and rows

- Density fits the use: a trading table is dense, an onboarding flow is airy. No wall of controls, no
  lone field floating in white space.
- Cards for things that stand alone (a project, a plan); a list of comparable items is rows with aligned
  columns, not a grid of identical cards. Never cards inside cards.
- Square elements with `size-*` (one value) rather than `w-*` and `h-*` that drift apart.

## 9. Optical details

- Adjust by a pixel when perception beats geometry: a play icon looks off-centre when centred, a round
  shape looks smaller than a square of the same size.
- Icon and text lockups balanced (icon at the text's cap height, same visual weight).
- Only useful scrollbars: test with "always show scroll bars" (macOS setting) to catch accidental
  `overflow: scroll` and 1px overflows.
