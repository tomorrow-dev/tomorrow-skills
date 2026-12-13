# Browser: screenshots, checks and journeys

Read before step 5 (look at it), when choosing a browser tool, or when a UI change touches a user journey.

Sources: the former Tomorrow Skills `ui` skill (journeys, `tomorrow-skills shots`, fresh eyes) and
`design` skill (taking the shots, one line per tool); the local `chrome-devtools` guidance (cheapest tool
per need, delegate after three calls, 2026-12); Playwright CLI 1.5x `screenshot` (playwright.dev/docs/cli,
checked 2026-12-13); Chrome DevTools MCP and Playwright MCP tool lists (checked 2026-12-13); Vercel Web
Interface Guidelines (verify on mobile, laptop and ultra-wide; Safari and low-power mode).

## Contents

1. Run the app
2. The shots
3. What to look for in each image
4. ui-check: overflow and targets
5. Which tool, cheapest first
6. Journeys
7. No browser at all

## 1. Run the app

Start the dev server or a preview build (`npm run dev`, `pnpm dev`, the project's command from its
instruction file) in the background and wait until the URL answers (`curl -sf <url>`), not a fixed
sleep. Static mockups: serve the folder (`npx serve`, `python3 -m http.server`). Seed realistic data;
an empty database only shows the empty state.

## 2. The shots

```sh
tomorrow-skills shots http://localhost:3000/invoices --full-page            # into shots/
tomorrow-skills shots http://localhost:3000/invoices --out shots/round-2 --full-page
```

Six images: 360x800, 768x1024 and 1440x900, each `light` and `dark` (`360-dark.png`). It uses the
Playwright CLI through `npx`; `npx playwright install chromium` once when the browser is missing. Shoot
each state you can reach (empty, loading, error: [states](states.md)) and the reduced-motion variant when
the change animates. Attach the changed shots to the pull request; do not commit them unless the project
keeps visual baselines.

The same capture without `tomorrow-skills`:

- Playwright CLI: `npx playwright screenshot --viewport-size 1440,900 --color-scheme dark --full-page <url> 1440-dark.png`.
- Playwright MCP: `browser_resize` (1440x900 or 360x800), `browser_emulate_media` with the colour scheme,
  `browser_navigate`, `browser_take_screenshot` with full page.
- Chrome DevTools MCP: `emulate` (viewport and `prefers-color-scheme`) or `resize_page`, `navigate_page`,
  `take_screenshot` with full page.
- The harness's own browser tool, when it declares one: use it first.

## 3. What to look for in each image

Open every image; a screenshot you did not look at proves nothing. In each: overflow and overlap,
truncated text that matters, a control pushed off-screen, a raw native control, misaligned edges,
inconsistent heights, unreadable contrast, an element the dark theme forgot (white input, dark logo on
dark, invisible border), the empty space at 1440 (a phone layout centred on a wide page), and whether one
thing reads first. Then score on the grid ([review](review.md)).

## 4. ui-check: overflow and targets

```sh
scripts/ui-check.sh http://localhost:3000/invoices
scripts/ui-check.sh http://localhost:3000/invoices --widths 320,360,1440 --min-target 24
```

Loads the page in Chromium at each width and reports:

- `overflow`: the document is wider than the viewport (horizontal scroll), with the widest offending
  elements;
- `small-target`: a visible button, link (outside running text), input or `role=button` smaller than the
  minimum in either dimension (24px by default, the WCAG 2.5.8 floor); at widths under 768 it also notes
  targets under 44px as `warn`, which does not fail.

Exit 0 clean, 1 findings, 3 when Node or Playwright is missing (install `@playwright/test` or
`playwright` in the project and `npx playwright install chromium`), 64 on a usage error. It complements
the shots; it does not replace looking at them. Accessibility checks beyond target size (axe, keyboard,
screen readers) belong to the `a11y-ux` hub.

## 5. Which tool, cheapest first

| Need | Cheapest tool |
|---|---|
| Six screenshots of a URL | `tomorrow-skills shots` (one command, no context cost) |
| Overflow and target sizes | `scripts/ui-check.sh` |
| The page's structure or text | an accessibility snapshot (`take_snapshot`, `browser_snapshot`), not a screenshot |
| One computed style or value | an evaluated expression (`evaluate_script`, `browser_evaluate`) |
| An interaction to check (open a menu, submit) | the browser tools: click, fill, then one screenshot |
| A whole journey, a fresh look | the `browser` agent in a fresh context |

Snapshots and evaluated expressions cost far less context than images; take a screenshot when the
question is visual. Beyond about three browser calls in a row, hand the rest to a subagent (the `browser`
agent) so the screenshots do not fill the main context; it returns findings, not images.

## 6. Journeys

A journey is a path a user takes to get something done: sign up, pay, find an order. For each journey a
change touches, the end-to-end test (Playwright, role and label locators, run against the real app) is
the `testing` hub's job; here, walk it once in the browser at 360 and 1440 to see what the test cannot:
a step that looks broken, a spinner that never settles, a toast hiding the next button. Keep the set
small: the journeys that make money or lose users.

## 7. No browser at all

When no capture tool works (no Node, no browser, a sandbox without network), the visual proof is missing:
do not declare the work done. Say on the ticket or in the answer that the screenshots could not be taken,
why, and what the person should run (`tomorrow-skills shots <url> --full-page`).
