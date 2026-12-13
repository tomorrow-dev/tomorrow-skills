# Coverage: frontend-ui

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 2, 3.1, 3.2 row 11,
3.3, 4.7 and 5) that falls to this hub, each stack it names, both absorbed skills and the common failures,
to where it lives, or why it is left out.

Sources: the research above (2026-12), ADR 0038, and the sources each reference cites (re-read
2026-12-13: Anthropic `frontend-design`, Impeccable, Vercel Web Interface Guidelines, ibelick
`baseline-ui`, Emil Kowalski's skills and "Great animations", shadcn/ui theming).

## Practices of section 4.7

| Practice | Where |
|---|---|
| Token plan before building (4-6 hex colours, 1-2 families, layout), reviewed against the brief | SKILL.md step 2, direction.md §5-6, checklist.md |
| Generated-design tells caught by grep: cream plus terracotta, ALL-CAPS eyebrows, `→` on buttons, purple-blue gradients | anti-slop.md §2, `scripts/slop-lint.sh` (`terracotta-accent`, `caps-eyebrow`, `arrow-cta`, `purple-gradient`), `tests/test-frontend-ui.sh` |
| Identical cards (not greppable line by line) | anti-slop.md §2 (review list), layout-spacing.md §8, review.md grid (consistency, density) |
| `PRODUCT.md` and `DESIGN.md` read before any UI task | SKILL.md step 1, direction.md §2, §7 |
| Every state: empty, loading (skeleton at final dimensions), error with recovery, long content | SKILL.md step 4, states.md, components.md §9, stack-nextjs-ui (`loading.tsx`, `error.tsx`), evals `list-every-state` |
| Motion: transform and opacity only, no `transition: all`, feedback ≤ 200ms, ease-out under 300ms, reduced motion, one orchestrated moment | SKILL.md rules, motion.md §1-5, `slop-lint.sh` (`transition-all`), evals `modal-motion` |
| Typography: ~65ch measure, `text-wrap: balance`, `tabular-nums`, ≤ 2 families | SKILL.md rules, typography.md §1-5, stack-tailwind-shadcn (utilities) |
| Colour from role-based scales, one accent, no literal hex outside tokens | SKILL.md rules, color-tokens.md §1-4, §7, `slop-lint.sh` (`raw-hex`) |
| `h-dvh` | layout-spacing.md §5, `slop-lint.sh` (`vh-height`), stack-tailwind-shadcn |
| Fixed z-index scale | layout-spacing.md §6, `slop-lint.sh` (`magic-z-index`), stack-tailwind-shadcn |
| Check at 390/768/1440 in light and dark, no horizontal scroll | SKILL.md step 5, browser.md §2-4, `tomorrow-skills shots` (360, stricter than 390), `scripts/ui-check.sh` (`overflow`) |
| Review findings carry line, reason, fix and P0-P3 | SKILL.md review mode, review.md §1-3, evals `review-severities` |
| State lives in the URL | interaction.md §1, stack-nextjs-ui (navigation) |
| Format with `Intl` | interaction.md §5, typography.md §5 |
| Next.js: `next/image`, `next/link`, metadata API | stack-nextjs-ui, checklist.md |

## Row 11 of section 3.2 (references, scripts, checklist, evals)

| Item | Where |
|---|---|
| anti-slop.md, typography.md, color-tokens.md, layout-spacing.md, motion.md, states.md, review.md (P0-P3), browser.md | references/ (plus direction.md, interaction.md, components.md, examples.md, rationalisations.md) |
| stack-tailwind-shadcn, stack-nextjs-ui | `src/_stacks/tailwind-shadcn.md`, `src/_stacks/nextjs-ui.md`, "Frontend UI" sections, `stacks:` in SKILL.md |
| stack-motion | Folded into motion.md §6 (Motion for React, `tw-animate-css`, View Transitions): one library section does not justify a shared stack file until a second hub needs it |
| `slop-lint.sh` | scripts/, tested by `tests/test-frontend-ui.sh` |
| `shots` (existing) | `tomorrow-skills shots` (`bin/lib/ui.sh`, `tests/test-ui.sh`), browser.md §2 |
| `ui-check` (horizontal scroll, target sizes) | `scripts/ui-check.sh`, tested by `tests/test-frontend-ui.sh` (usage, missing tool; the browser run was smoke-tested on 2026-12-13 with Playwright 1.52) |
| Done: token plan before build; screenshots at three widths in both themes; slop-lint green | checklist.md |
| Eval: brief graded on tells | evals/evals.json (`landing-generated-tells`, `review-severities`) |

## Section 2: third-party and local skills absorbed

| Source | What was taken | Where |
|---|---|---|
| Anthropic `frontend-design` 1.1.1 | Token plan, two passes, review against the default, generated-design tells, template chrome, one focal point, one orchestrated moment, self-critique from screenshots, remove one element, quality floor | direction.md, anti-slop.md, motion.md §1, review.md §5, §7 |
| `glow-up` (local) | Stays explicit; linked for full redesigns, never triggered from here | SKILL.md (last paragraph), direction.md §8 |
| `chrome-devtools` (local) | Cheapest tool per need; hand over to a subagent beyond about three browser calls | browser.md §5 |

## Section 3.3 and the absorbed Tomorrow Skills skills

| Item | Where |
|---|---|
| `ui` skill: journeys run end to end | browser.md §6 (the test itself is `testing`'s e2e-playwright.md) |
| `ui` skill: screenshots at three widths, light and dark, looked at one by one, attached not committed | SKILL.md step 5, browser.md §2-3 |
| `ui` skill: fresh eyes through the `browser` agent | SKILL.md step 6, review.md §6, browser.md §5 (the agent stays in `src/tomorrow-ui/agents/browser.md`) |
| `ui` skill: accessibility (keyboard, names, contrast, axe) | Left to `a11y-ux` (research 3.3); this hub keeps only the contrast floor (color-tokens.md §6) and target size in `ui-check.sh` |
| `design` skill: interfaces (find the base, mockups to choose from, direction sentence, components not defaults, layout) | SKILL.md steps 1-3, direction.md, components.md §1, layout-spacing.md |
| `design` skill: the counter-example and before/after examples | direction.md §1, examples.md |
| `design` skill: the scored screenshot loop (ten criteria out of 5, fix under 4, three rounds) | SKILL.md step 5, review.md §4-5 |
| `design` skill: the fresh-context judge and its dossier | SKILL.md step 6, review.md §6 |
| `design` skill: taking the shots with any tool; no tool means not done | browser.md §2, §7 |
| `design` skill: component patterns (tokens, buttons, field, select, choices, tabs, card and row, states) | components.md |
| `design` skill: visual criteria in frame and plan tickets, shots as proof for verify, review blocks on raw native controls | harness/tmrw.md, review.md §2 (P1), checklist.md |
| `design` skill: code structure (deep modules, information hiding, seams, improving an architecture) | Left out: the `architecture` hub (research 3.3: `adr` and `design` merge there) |

## Section 3.1 and 5 mechanisms

| Mechanism | Where |
|---|---|
| Iron laws | SKILL.md ("No 'done' without proof", screenshots as part of the proof); rationalisations.md |
| Symptom to reference table | SKILL.md "Where to read more" |
| Scripts as oracle, `--help`, exit codes, missing tool skipped cleanly | `slop-lint.sh` (0, 1, 64), `ui-check.sh` (0, 1, 3, 64) |
| Done checklist, each line with a command or marked manual | checklist.md |
| Rationalisation tables and red flags, pressure evals | rationalisations.md, evals `pressure-calm-clean-native`, `pressure-skip-dark` |
| Fresh-context agent for review | review.md §6, the `browser` agent |
| Versioned rules with dates | every reference's Sources line; stack files |
| Provider and harness agnostic core | SKILL.md names commands and files only; Tomorrow Code specifics in harness/tmrw.md |

## Common failures

| Failure | Where |
|---|---|
| Raw native controls under a "calm" brief | direction.md §1, components.md §1, examples.md, evals `pressure-calm-clean-native` |
| Dark mode forgotten or inverted | color-tokens.md §5, rationalisations.md, evals `pressure-skip-dark` |
| A lone spinner, "No data" | states.md §2-3, examples.md |
| Layout shift when content or fonts load | states.md §3, typography.md §7, stack-nextjs-ui (`next/font`, `next/image`) |
| Overflow at 360 from long content | states.md §5, layout-spacing.md §1, `ui-check.sh` |
| `outline: none` without a replacement | states.md §6, `slop-lint.sh` (`focus-removed`) |
| Palette classes and `dark:` everywhere instead of tokens | stack-tailwind-shadcn, color-tokens.md §7 |
| Dynamic Tailwind class names not generated | stack-tailwind-shadcn (pitfalls) |
| `"use client"` on whole pages; hydration mismatch on dates and theme | stack-nextjs-ui |
| Self-scoring all 5 on the first round | review.md §5-6, rationalisations.md |
| Shots never opened, or none taken | browser.md §3, §7 |

## Left out

| Practice | Why |
|---|---|
| WCAG 2.2 AA audit, APG keyboard contracts, forms errors and ARIA, screen readers, UX writing, Nielsen heuristics | `a11y-ux` (research 4.8); linked from SKILL.md, states.md, interaction.md |
| End-to-end tests of journeys (locators, auth, traces) | `testing` (e2e-playwright.md); browser.md walks the journey only to see it |
| Core Web Vitals, bundle size, image and font performance budgets | `perf`; only layout-shift prevention by design is here |
| SEO metadata depth, marketing copy, pricing pages as copy | `gtm` |
| Native mobile UI (Expo, Flutter, SwiftUI) | `mobile` |
| Module and component architecture, state management choice | `architecture` |
| Full redesign from scratch (brainstorm, new design system) | An explicit workflow the person starts (`glow-up` locally); direction.md §8 |
| Visual regression baselines (pixel diffs in CI) | `testing` and `ci-cd` when a project adopts them; browser.md says not to commit shots otherwise |
| ui-ux-pro-max style and palette databases | Not adopted: a list of ready palettes pushes toward the defaults this hub fights; the direction comes from the subject |
