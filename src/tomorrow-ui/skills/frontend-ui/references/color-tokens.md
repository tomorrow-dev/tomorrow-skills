# Colour and tokens

Read when choosing a palette, adding a colour, theming dark mode, or when a component uses a literal
colour.

Sources: Radix Colors, "Understanding the scale" (radix-ui.com/colors/docs/palette-composition, re-read
2026-12-13: twelve steps, each with a role); shadcn/ui "Theming" (ui.shadcn.com/docs/theming, re-read
2026-12-13: background and foreground pairs, `oklch()`, `.dark` overrides); Anthropic `frontend-design`
1.1.1 (palettes to avoid, re-read 2026-12-13); ibelick `baseline-ui` (one accent per view, re-read
2026-12-13); Vercel Web Interface Guidelines (tinted borders and shadows, `color-scheme`, `theme-color`,
re-read 2026-12-13); WCAG 2.2 contrast minimums (w3.org/TR/WCAG22, 1.4.3 and 1.4.11).

## Contents

1. Roles, not colours
2. Building the palette
3. Scales and steps
4. One accent
5. Dark mode
6. The contrast floor
7. No literal colour outside tokens

## 1. Roles, not colours

Components name what a colour does, never what it is: `--background`, `--surface` (cards, popovers),
`--text`, `--muted` (secondary text), `--border`, `--accent` (the one brand or action colour), `--danger`,
plus `--success` and `--warning` only when the product has those states. Each surface role has a
foreground pair (`--accent` and `--accent-foreground`) so text on it is always defined. A role-based
token survives a rebrand and a dark theme; `--blue-500` in a button does not.

## 2. Building the palette

- Four to six named roles in the plan ([direction](direction.md)), drawn from the subject: materials,
  light, the vernacular of the field. Neutrals tinted slightly toward the accent's hue read as designed;
  pure greys read as default.
- Prefer `oklch()` for definitions: equal lightness steps look equal, and hue shifts are predictable.
  Hex is fine in the tokens file when the project uses it.
- Avoid the generated defaults: cream with terracotta, near-black with an acid accent, purple-to-blue
  gradients, tinted near-black (`#0B0B0B`, `#111`) as a stand-in for a designed dark surface
  ([anti-slop](anti-slop.md)).
- Charts: a categorical palette that survives colour blindness (distinct lightness, not only hue), and a
  label or pattern next to colour.

## 3. Scales and steps

When a role needs shades (hover, selected, subtle backgrounds), use a scale with fixed roles per step, as
Radix does: steps 1-2 app backgrounds, 3-5 component backgrounds (rest, hover, pressed), 6-8 borders
(subtle, normal, strong focus), 9-10 solid fills (rest, hover), 11 low-contrast text, 12 high-contrast
text. Hover and active states move one step; focus and selected states have more contrast than rest,
never less.

`color-mix(in oklch, var(--accent) 12%, transparent)` derives subtle tints from a token without adding a
new literal.

## 4. One accent

One accent per view carries the main action and the current selection. A second saturated colour
competes with it; status colours (danger, success) appear only where the status is. Grey text on a
coloured background loses contrast: use the role's foreground token.

## 5. Dark mode

- Designed, not inverted: every role has a dark value chosen for the dark surface. Surfaces step lighter
  as they rise (background, then surface, then popover); shadows weaken, so borders and lighter surfaces
  carry elevation.
- No pure white text on pure black: off-white (around 90-95% lightness) on a dark surface (around 12-18%).
  Re-tune the accent: the light-mode accent is usually too dark and too saturated on black.
- Every element checked: borders, focus rings, shadows, images and logos (a dark logo on dark), charts,
  code blocks, scrollbars, native controls (`color-scheme: dark` on `html` so they follow).
- Switch with `prefers-color-scheme`, a class (`.dark`) or a `data-theme` attribute, one mechanism per
  project; avoid a flash of the wrong theme by setting it before first paint (an inline script or the
  framework's provider). `<meta name="theme-color">` per scheme matches the background.

## 6. The contrast floor

Text at 4.5:1 (3:1 for 24px, or 18.7px bold, and up), UI parts and focus indicators at 3:1 against what
is next to them, in both themes. This is a floor, not a design criterion; the audit and its tooling are
in the `a11y-ux` hub. APCA gives better perceptual guidance for dark themes and thin type; use it to tune,
WCAG 2.2 to pass.

## 7. No literal colour outside tokens

Hex, `rgb()` and Tailwind palette classes (`bg-blue-600`) in components bypass the theme: they ignore dark
mode and the next rebrand. Components use role utilities (`bg-background`, `text-muted-foreground`) or
`var(--…)`. `scripts/slop-lint.sh` reports hex in components and in CSS declarations outside custom
properties (`raw-hex`). Adding a colour: define it in the tokens file for both themes, expose it as a role
(`stack-tailwind-shadcn.md` shows the `@theme inline` step), then use it.
