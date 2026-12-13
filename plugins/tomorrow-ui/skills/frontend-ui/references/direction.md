# Direction: the base, the brief and the token plan

Read before building a new screen or product, when no design base exists, or when a brief says "make it
beautiful", "calm and clean", "modern".

Sources: Anthropic `frontend-design` skill 1.1.1 (github.com/anthropics/skills, re-read 2026-12-13: two
passes, plan then build, 4-6 named hex colours, review the plan against the generic default); Paul Bakaus,
Impeccable (github.com/pbakaus/impeccable, Apache-2.0, re-read 2026-12-13: `PRODUCT.md` and `DESIGN.md` as
the project's memory of intent and taste); Emil Kowalski, `learn-taste` (github.com/emilkowalski/skills,
re-read 2026-12-13: corrections become rules in `DESIGN.md`); the former Tomorrow Skills `design` skill
(the counter-example, mockups to choose from). Rewritten, not copied.

## Contents

1. The counter-example
2. Find the base
3. No base: let the person choose
4. The brief
5. The token plan
6. Check the plan against the default
7. Write it down
8. Full redesigns

## 1. The counter-example

A ticket asked for a "calm, clean art direction". It shipped a page of the browser's own controls: a date
input showing `mm/dd/yyyy`, a grey `select`, bare radios in a fieldset with its default groove, one
column, the same weight everywhere, no component of the project, and criteria that only said "contrast
AA". Every test passed. Nobody would call it designed. "Calm and clean" is a direction to execute with
care, not permission to leave the defaults. The before and after is in [examples](examples.md).

## 2. Find the base

In this order, stopping at what exists:

1. `PRODUCT.md` (who the product is for, its voice, its jobs) and `DESIGN.md` (tokens, components,
   rules, corrections the team made before). They outrank this hub.
2. Tokens: `:root` custom properties, Tailwind `@theme`, `tailwind.config.*`, a `theme.ts`, a tokens
   JSON. `grep -rnE -- '--(color|background|primary|accent|radius)' --include='*.css' .` finds most.
3. A component library: `components/ui/` (shadcn/ui), a design-system package in the workspace, Radix,
   Base UI, React Aria, Headless UI, Vuetify, Skeleton. Its components win over hand-made ones.
4. Two screens that look intended (recent, used, polished). Match their density, radii and voice.

Done when you can name the tokens and components you will reuse, or say nothing exists.

## 3. No base: let the person choose

A new product or a screen with no precedent is a product decision, not a coding detail. Build two or
three directions as small static pages on the ticket's real content (real labels, real data shapes, not
lorem ipsum), different enough to be a real choice: say, quiet and paper-like, dense and technical, bold
and editorial. Show each at desktop and phone width. Ask which one, with your recommendation first. The
choice becomes the project's base: tokens in one file, a short `DESIGN.md`.

Under a ticket harness or an unattended run, do not block: pick the recommended one, say so in one line
with the assumption, and keep the others as links.

## 4. The brief

When the brief does not name the subject, the audience and the main job, state them as assumptions:
"a booking tool for tired parents on a phone at 22:00, the job is to rebook a cancelled class in under a
minute". Draw the visual choices from that world: its materials, its vernacular, its pace. A trading
dashboard and a children's library do not share a palette, a density or a type scale.

Follow any direction the brief or `DESIGN.md` gives, even a common one. Where it leaves a choice open,
avoid the defaults listed in [anti-slop](anti-slop.md).

## 5. The token plan

Write it before the first component, in the tokens file (or the ticket when the base already exists):

- **Direction sentence**: tone, what it borrows from, what it refuses. "Quiet and paper-like: a warm
  off-white, one ink-blue accent, generous 16/24 rhythm, the date range as the hero of the form."
- **Colour**: four to six named roles (background, surface, text, muted, accent, danger; border derived)
  with hex or `oklch()` values and their dark counterparts. One accent. [color-tokens](color-tokens.md)
- **Type**: one family, or two clearly distinct ones, with roles (display, body, mono only if code is
  content) and a scale. [typography](typography.md)
- **Space and shape**: a 4- or 8-based spacing scale, control height, radii by level (control, card,
  dialog), shadows by elevation. [layout-spacing](layout-spacing.md)
- **Layout concept** in one sentence, with a rough wireframe (ASCII is fine) for the main screen and the
  alignment choice (left, centred, justified).
- **One motif** that makes the screen recognisable: a type treatment, a shape, a use of colour, the
  subject's most characteristic element up front. Everything else stays quiet.
- **Motion**: the one orchestrated moment, if any. [motion](motion.md)

## 6. Check the plan against the default

For each line of the plan, ask: is this what I would have chosen for any brief? If yes, revise it and
note why. The swap test: put the competitor's or another product's name on the mockup; if nothing feels
wrong, the direction is not specific yet. Then remove one element that does not serve the brief.

## 7. Write it down

- The direction sentence and token plan go in the ticket or the pull request.
- Decisions that should outlive the task go in `DESIGN.md`: tokens, component choices, and corrections.
  When the person corrects a visual choice ("too much shadow", "less rounded"), turn it into a rule there
  so the next session does not repeat it.
- Keep a short note of directions tried and rejected, so a later pass does not try them again.

## 8. Full redesigns

A redesign from scratch (brainstorm, a new design system, production, review) is a longer, explicit
workflow the person starts on purpose. This hub is the everyday floor for any UI change; it hands over to
such a workflow only when the person asks for a redesign, never on its own.
