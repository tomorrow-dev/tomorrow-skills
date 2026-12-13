---
name: frontend-ui
description: Build and review interfaces that look designed, not generated - find the project's design base, fix a visual direction and a token plan before code, catch generated-design tells (slop-lint), get type, colour, layout and motion right, design every state, review findings P0-P3, and prove it with screenshots at phone, tablet and desktop widths in light and dark, scored, then judged in a fresh context. Use when creating or restyling a page, screen, component, form, dashboard or landing page in *.tsx, *.jsx, *.vue, *.svelte, *.css or *.scss, with Tailwind or shadcn/ui, and on "fais-le beau", "maquette", "direction artistique", "refais l'écran", "ce composant", "dark mode", "captures d'écran", "ça fait template". Not for a WCAG or screen-reader audit (a11y-ux), page speed or Core Web Vitals (perf), writing end-to-end tests (testing), a component that crashes (debug), API routes or data (backend-data), SEO or marketing copy (gtm), native mobile apps (mobile).
invocation: auto
stacks: [tailwind-shadcn, nextjs-ui]
---

# Frontend UI

The floor is a screen a designer would sign, not one that merely works. A form of raw browser controls in
one column passes every functional test and still says "nobody designed this"; a page of purple gradients,
identical cards and all-caps eyebrows says "a model made this". Both come from shipping the first default.
The cure is cheap: decide before coding, then look at the result as a user would.

**No "done" without proof.** The checks ran in this session and their output says they pass. For a UI,
the proof includes screenshots you looked at.

## Steps

1. **Find the base.** Read `PRODUCT.md` and `DESIGN.md` when they exist, then the tokens (CSS variables,
   `@theme`, a theme file), the component library (`components/ui/`, a design-system package) and two
   screens that look intended. Reuse before inventing. Done when you can name the tokens and components
   you will use, or say that none exist. [direction](references/direction.md)
2. **Direction before code.** Ground it in the subject: who uses it, for what, in what state of mind.
   Write the token plan: four to six named colours with their dark values, one or two typefaces with
   roles and a scale, a spacing scale, the layout concept in a sentence, one motif. Check each choice
   against the generic default; one you would make for any brief is not a choice. No base and a real
   choice to make: two or three small mockups on the real content, and the person picks. Done when the
   direction sentence and the tokens exist in one file. [direction](references/direction.md)
3. **Build on components and tokens.** No raw native control visible (date, select, checkbox, radio, file,
   range, fieldset): styled to the tokens or replaced by an accessible component. No literal colour,
   size or z-index outside the tokens. Done when `scripts/slop-lint.sh` exits 0 on the changed files.
   [components](references/components.md), [anti-slop](references/anti-slop.md)
4. **Every state.** Empty (says what to do next), loading (skeleton at final size), error (what happened,
   how to recover), partial (one item, a thousand, a very long name), plus hover, focus-visible, active,
   disabled and busy on every control. Done when each state can be shown on demand.
   [states](references/states.md), [interaction](references/interaction.md)
5. **Look at it.** Run the app, then `tomorrow-skills shots <url> --full-page` (360, 768 and 1440 wide,
   light and dark) and `scripts/ui-check.sh <url>` (horizontal overflow, small targets). Open every image.
   Score the shots on the ten criteria of the review grid; fix anything under 4 and go round again, three
   rounds at most, saying what stays under 4. No capture tool at all: the work is not done; say so.
   Done when the last round's scores and shots are attached. [browser](references/browser.md)
6. **Fresh eyes.** Hand a subagent in a fresh context only the dossier: the shots, the brief or ticket
   criteria, the direction sentence, two reference screens. It scores on the same grid without your code
   or scores; any criterion under 4 sends you back to step 5. Done when its scores sit next to yours.
   [review](references/review.md)

## Rules worth their why

- **Type.** Body measure about 65 characters, `text-wrap: balance` on headings, `pretty` on body,
  `tabular-nums` where numbers compare, two families at most. [typography](references/typography.md)
- **Colour.** Role-based tokens (background, surface, text, muted, border, accent, danger) from a scale,
  one accent per view, dark mode designed (surfaces lighter as they rise), never inverted.
  [color-tokens](references/color-tokens.md)
- **Layout.** A grid and a spacing scale; related things closer than unrelated ones; `h-dvh`, never
  `h-screen`; a fixed z-index scale; no horizontal scroll at 360. [layout-spacing](references/layout-spacing.md)
- **Motion.** Only `transform` and `opacity`, never `transition: all`; feedback within 200ms, ease-out
  under 300ms; `prefers-reduced-motion` honoured; one orchestrated moment per page, not fade-up on every
  section. [motion](references/motion.md)
- **State in the URL** (filters, tabs, pagination), dates and numbers through `Intl`, links for
  navigation. [interaction](references/interaction.md)

## Review mode

Reviewing a UI diff or screen: each finding gives `file:line`, what is wrong, why it matters, the fix and
a severity. **P0** breaks a journey or hides content (overflow, invisible text in dark, a control that
does nothing); **P1** visibly off or a missing state; **P2** inconsistency or a generated-design tell;
**P3** polish. [review](references/review.md)

## Where to read more

| Situation | Read |
|---|---|
| No design base, a new product, a direction to choose | [direction](references/direction.md) |
| "It looks generated", purple gradients, eyebrows, identical cards | [anti-slop](references/anti-slop.md) |
| Fonts, scale, measure, numbers | [typography](references/typography.md) |
| Palette, tokens, dark mode, contrast floor | [color-tokens](references/color-tokens.md) |
| Grid, spacing, responsive, z-index, radii, shadows | [layout-spacing](references/layout-spacing.md) |
| Transitions, easing, durations, reduced motion | [motion](references/motion.md) |
| Empty, loading, error, long content | [states](references/states.md) |
| URL state, optimistic updates, forms behaviour, `Intl` | [interaction](references/interaction.md) |
| Buttons, fields, select, radio cards, tabs, rows | [components](references/components.md) |
| Screenshots, the scored loop, which browser tool | [browser](references/browser.md) |
| Severities, the ten-criteria grid, the judge's dossier | [review](references/review.md) |
| Before and after, worked | [examples](references/examples.md) |
| "It works, ship it", "calm means plain", "no time for dark" | [rationalisations](references/rationalisations.md) |

## Stacks

`references/stack-tailwind-shadcn.md` (Tailwind v4 `@theme`, shadcn/ui tokens, `cn`, variants) and
`references/stack-nextjs-ui.md` (`next/font`, `next/image`, `next/link`, metadata, loading and error
files) are copied in at build time; read the one the project uses.

## Scripts

- `scripts/slop-lint.sh [files...]`: generated-design tells and token leaks, one `file:line: rule` each.
  Exit 1 on a finding; a line carrying `slop: allow <reason>` is skipped.
- `scripts/ui-check.sh <url> [--widths 360,768,1440] [--min-target 24]`: horizontal overflow and targets
  smaller than the minimum, in a real browser. Exit 1 on a finding, 3 when Node or Playwright is missing.

Accessibility in depth (WCAG, keyboard, screen readers) is the `a11y-ux` hub; a full redesign from
scratch is an explicit workflow, not this everyday floor. Every line of [checklist.md](checklist.md)
holds before "done". Domain map: [coverage](references/coverage.md).
