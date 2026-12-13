# Motion

Read before adding a transition or animation, when something janks or jumps, and when reviewing motion.

Sources: Emil Kowalski, "Great animations" (emilkowal.ski/ui/great-animations, re-read 2026-12-13: under
300ms, ease-out by default, transform and opacity, interruptible, no motion on keyboard actions repeated
all day) and his skills (github.com/emilkowalski/skills, re-read 2026-12-13); ibelick `baseline-ui`
(feedback within 200ms, no animating layout properties, `will-change` only during an animation, pause
off-screen loops, re-read 2026-12-13); Vercel Web Interface Guidelines (CSS, then WAAPI, then a
library; never `transition: all`; cancelable; origin where motion starts; pause controls after 5s,
re-read 2026-12-13); Anthropic `frontend-design` 1.1.1 (one orchestrated moment, no fade-up on every
section, re-read 2026-12-13); Motion for React 12.x (motion.dev, `motion/react`, `useReducedMotion`,
checked 2026-12-13); WCAG 2.2 2.2.2 and 2.3.3.

## Contents

1. When to animate
2. What to animate
3. Timing and easing
4. Interruption
5. Reduced motion
6. Tools
7. Performance
8. Review questions

## 1. When to animate

Motion earns its place when it explains a change: where a panel came from, that a value was saved, that
an item moved. It costs attention every time it plays, so weigh how often the user will see it.

- Yes: opening and closing (dialogs, menus, sheets), a state change the eye might miss (added to cart,
  saved), spatial continuity (a list item expanding into its detail).
- One orchestrated moment per page at most for non-user-triggered motion: a page-load sequence or a
  single reveal. Not fade-and-slide on every section, not hover lift on every card.
- No: keyboard shortcuts and actions repeated many times a day (command palette, list navigation),
  tooltips after the first in a group, anything that delays the user getting to content.

## 2. What to animate

- Only `transform` (translate, scale, rotate) and `opacity`: they skip layout and paint and stay smooth.
  Never `width`, `height`, `top`, `left`, `margin`, `padding`; avoid `background` and `color` except on
  small local elements.
- List the properties: `transition: opacity 150ms ease-out, transform 150ms ease-out`, never
  `transition: all` (`transition-all`): it animates what you did not mean, including layout.
- Height changes (accordions): animate `grid-template-rows: 0fr` to `1fr`, or a library's layout
  animation, or scale-and-fade; not raw `height`.
- Anchor `transform-origin` where the motion starts (a menu scales from its trigger, not from centre).
  SVG: wrap in `<g>` with `transform-box: fill-box; transform-origin: center`.

## 3. Timing and easing

- Feedback to an input (press, toggle, hover) within 100 to 200ms.
- Enter transitions 150 to 250ms with `ease-out` (fast start, the element arrives where the eye is);
  exits faster than enters, `ease-in` or shorter `ease-out`. Under 300ms for anything in a working
  flow; a 500ms enter on a frequent action feels slow.
- Larger distance or size, slightly longer; small elements, shorter.
- `ease-in-out` for elements moving on screen from one place to another; `linear` only for progress and
  continuous rotation. Stay with standard curves or the project's tokens (`--ease-out`, `--duration-fast`)
  rather than one-off cubic-beziers.
- Springs for gestures and drag (they carry velocity); duration-based for simple state changes.
- Stagger lists by 20 to 50ms per item, capped so the last item lands within about 300ms.

## 4. Interruption

Users act mid-animation. A transition must redirect from where it is to the new target (CSS transitions
and springs do; keyframe animations restart and jump). Closing a menu while it opens reverses smoothly;
a click during an exit is not lost. Animations never block input.

## 5. Reduced motion

`prefers-reduced-motion: reduce` gets a variant, not nothing: replace movement (slide, scale, parallax,
bounce) with an opacity fade or an instant change; stop auto-playing loops and parallax. Essential motion
(a progress bar) stays. Motion over 5 seconds next to other content has pause, stop or hide controls
(WCAG 2.2.2). Test it: emulate the preference in the browser and take a screenshot pass.

```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation-duration: 1ms !important; animation-iteration-count: 1 !important;
    transition-duration: 1ms !important; scroll-behavior: auto !important; }
}
```
The blanket rule is a safety net; design the reduced variant for the important transitions.

## 6. Tools

Prefer, in order: CSS transitions and `@keyframes`; the Web Animations API (`element.animate()`); a
library when you need layout animations, shared-element transitions, exit animations in React or
gestures. Motion for React (`import { motion, AnimatePresence, useReducedMotion } from "motion/react"`,
the package formerly `framer-motion`) is the common choice; `tw-animate-css` gives enter and exit
utilities for Tailwind v4 (shadcn/ui uses it). The View Transitions API (`document.startViewTransition`,
same-document in all major browsers by 2025) animates route and state changes with CSS.

## 7. Performance

- Target 60fps; check with the browser's performance panel and the "rendering: frame rendering stats".
- `will-change: transform` only while animating, removed after; never on many elements at rest.
- No animated `blur()` or `backdrop-filter` on large surfaces; no animating large images or full-screen
  layers.
- Pause looping animations off-screen (`IntersectionObserver`) and in background tabs.
- JS-driven animations drop frames when the main thread is busy; CSS and WAAPI on transform and opacity
  run on the compositor.

## 8. Review questions

For each animation in the diff: what change does it explain? How often will a user see it? Is it under
300ms, ease-out on enter, transform and opacity only, interruptible, with a reduced-motion variant?
If it explains nothing, remove it.
