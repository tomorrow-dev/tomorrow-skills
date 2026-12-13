# Coverage: a11y-ux

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 2, 3.1, 3.2 row
12, 3.3, 4.8 and 5) that falls to this hub, each stack it names and each common failure, to where it
lives, or why it is left out.

Sources: the research above (2026-12), ADR 0038, and the sources each reference cites.

## Practices of section 4.8

| Practice | Where |
|---|---|
| Pinned axe and pa11y | `scripts/audit-a11y.sh` (`@axe-core/cli@4.14.1`, `pa11y@10.0.0`), audit.md §1, `tests/test-a11y-ux.sh` |
| The script fails when a report is missing | `audit-a11y.sh` exit 2, audit.md §1, rationalisations.md, `tests/test-a11y-ux.sh` |
| Severity triage; done means 0 Critical and 0 Serious | SKILL.md "Prove it", audit.md §2, checklist.md line 1-2 |
| Anything not tested is marked "manual", never verified | SKILL.md, audit.md §4 and §6, checklist.md, the script's last lines, harness/tmrw.md |
| Native HTML before ARIA | SKILL.md step 1, wcag22-aa.md §2, apg-patterns.md §1, rationalisations.md |
| Contrast 4.5:1 text, 3:1 large text and UI parts | SKILL.md step 4, wcag22-aa.md §3 (1.4.3, 1.4.11) |
| Targets at least 24px (44px on mobile) | SKILL.md step 4, wcag22-aa.md §4 (2.5.8, 2.5.5) |
| Focus visible and not obscured (2.4.11) | SKILL.md step 3, wcag22-aa.md §4, checklist.md (outline grep) |
| Dialogs trap focus, close on Escape, return focus | SKILL.md step 3, apg-patterns.md §3 and §11, checklist.md, evals `modal-focus-return` |
| Composite widgets follow the APG keyboard contract | SKILL.md step 3, apg-patterns.md §2, §5-§7, §10 |
| Reflow at 320px and 200% zoom | SKILL.md step 4, wcag22-aa.md §3 (1.4.10) and §8, audit.md §4 |
| Forced-colors mode | SKILL.md step 4, wcag22-aa.md §8, audit.md §4 |
| `aria-live` on toasts | SKILL.md step 5, apg-patterns.md §9, wcag22-aa.md §6 (4.1.3), stack-nextjs |
| Alternatives to drag (2.5.7) | wcag22-aa.md §4, apg-patterns.md §10 |
| No redundant entry (3.3.7) | SKILL.md "Forms", wcag22-aa.md §5, forms.md §7 |
| Accessible authentication (3.3.8) | SKILL.md "Forms", wcag22-aa.md §5, forms.md §8 |
| Consistent help (3.2.6) | wcag22-aa.md §5, heuristics-nielsen.md §3 (heuristic 10) |
| Error next to the field | SKILL.md "Forms", forms.md §5 |
| Focus on the first error | SKILL.md "Forms", forms.md §5, stack-nextjs, checklist.md |
| `aria-invalid` and `aria-describedby` | SKILL.md "Forms", forms.md §5 and §9, checklist.md |
| `autocomplete` | SKILL.md "Forms", forms.md §2, wcag22-aa.md §3 (1.3.5) |
| Paste allowed | SKILL.md "Forms", forms.md §2 and §8, checklist.md |
| Submit not pre-disabled | SKILL.md "Forms", forms.md §6, checklist.md, rationalisations.md |
| Input text at least 16px | SKILL.md "Forms", forms.md §2 |
| UX writing: specific action labels | SKILL.md "Words", ux-writing.md §2 and §11 |
| UX writing: errors that say how to fix | SKILL.md "Words", ux-writing.md §4 |
| UX writing: meaningful link text | SKILL.md "Words", ux-writing.md §3, wcag22-aa.md §4 (2.4.4) |
| Nielsen severity 0-4 per screen | SKILL.md "Prove it" step 3, heuristics-nielsen.md §2-§5 |

## Row 12 of section 3.2 (references, scripts, checklist, evals)

| Item | Where |
|---|---|
| wcag22-aa.md, apg-patterns.md, forms.md, ux-writing.md, heuristics-nielsen.md | references/ (plus audit.md, rationalisations.md) |
| stack-nextjs-react | `src/_stacks/nextjs.md` section "Accessibility", `stacks: [nextjs]`: React 19 forms and components live there, no separate React stack |
| `audit-a11y.sh` (pinned axe + pa11y, fails when a report is missing) | scripts/, tested by `tests/test-a11y-ux.sh` with a fake `npx`; skips with exit 3 when `npx` or `jq` is missing |
| `keyboard-walk.ts` | Not a script: a keyboard walk depends on each app's widgets, so it is a Playwright test template in apg-patterns.md §11 that the project keeps, plus the manual walk in audit.md §4 |
| Done: 0 Critical/Serious; untested items marked manual, never verified | checklist.md |
| Evals: faulty HTML fixtures (div button, unlabeled input, modal without focus return) | `evals/fixtures/*.html`, inlined in evals `div-button`, `unlabeled-input`, `modal-focus-return` |

## Third-party skills (section 2) and section 3.3

| Item | Where |
|---|---|
| `ux-designer` (origin unknown): heuristic review only, once its origin is verified | Origin not verified, so nothing taken from it; the heuristic review comes from NN/g directly (heuristics-nielsen.md) |
| `tomorrow-ui/ui`: the a11y section moves to `a11y-ux` | Keyboard (SKILL.md step 3), names (step 2), contrast (step 4), "automation catches a part" (audit.md §3). The `ui` skill itself is absorbed by `frontend-ui` and is not edited here |
| addyosmani `accessibility-engineering` | Triage, manual passes, rationalisations, "manual, never verified" (audit.md, rationalisations.md), rewritten |
| Community-Access `accessibility-agents` | Severity triage and the audit-then-fix loop (audit.md §2); its per-role agents are left out (below) |

## Section 3.1 and 5 mechanisms

| Mechanism | Where |
|---|---|
| Iron laws (root cause, proof, secrets) | SKILL.md (proof at the end); audit.md §2 (fix the component, the root cause, not each page); no secret involved |
| Symptom to reference table | SKILL.md "Where to read more" |
| Scripts as oracle, `--help`, exit codes, missing tool skipped cleanly | `audit-a11y.sh` (0, 1, 2, 3, 64) |
| Done checklist with a command or grep per line, manual otherwise | checklist.md |
| Rationalisation tables and red flags, pressure evals | rationalisations.md, apg-patterns.md §12, forms.md §10, heuristics-nielsen.md §6; evals `pressure-div-onclick`, `pressure-axe-green` |
| Versioned rules with dates | every reference's Sources line; versions in the script and the stack section |
| Provider and harness agnostic core | SKILL.md names commands and files only; Tomorrow Code specifics in harness/tmrw.md |

## Common failures

| Failure | Where |
|---|---|
| `div` or `span` with `onClick` | SKILL.md step 1, apg-patterns.md §1 and §12, checklist.md grep, eval `div-button` |
| Placeholder as label, unlabelled input | forms.md §1, checklist.md, eval `unlabeled-input` |
| Modal without focus move, trap, Escape or return | apg-patterns.md §3, eval `modal-focus-return` |
| `outline: none` with no replacement | wcag22-aa.md §4 (2.4.7), checklist.md grep |
| `role="menu"` on site navigation | apg-patterns.md §5 |
| Live region inserted with its message (not announced) | apg-patterns.md §9 |
| `aria-label` differing from the visible label (2.5.3) | wcag22-aa.md §4, apg-patterns.md §12 |
| Focus ring in `box-shadow` vanishing in forced colors | wcag22-aa.md §8 |
| Zoom blocked by the viewport meta | stack-nextjs, wcag22-aa.md §3 (1.4.4) |
| Form cleared after a server error (React 19 reset) | forms.md §5, stack-nextjs |
| Missing axe report read as a pass; ChromeDriver mismatch | audit-a11y.sh exit 2, audit.md §1 |
| "Accessible" claimed after an automated run | audit.md §6, rationalisations.md, eval `pressure-axe-green` |
| "OK", "Submit", "click here", "Something went wrong" | ux-writing.md §2-§4 and §10, checklist.md grep, eval `ux-copy-errors` |

## Left out

| Practice | Why |
|---|---|
| Visual design, tokens, layout, screenshots at each width, motion design | `frontend-ui`; this hub keeps only the accessibility bar (contrast, reflow, reduced motion) |
| End-to-end test setup and Playwright practice | `testing`; this hub gives the axe and keyboard test snippets only |
| Marketing, landing and SEO copy | `gtm`; ux-writing.md covers interface text only |
| Documentation prose and its style | `docs` |
| Page speed and Core Web Vitals | `perf` |
| Native mobile accessibility (UIKit, SwiftUI, Jetpack Compose, React Native `accessibilityRole`) | `mobile`, with its research; the WCAG and APG principles here still apply |
| PDF, document and e-mail accessibility | Not in the research; no hub owns it yet |
| WCAG AAA conformance | Not the bar of any law cited; cheap AAA items noted in wcag22-aa.md §1 and §7 |
| Per-role accessibility agents (Community-Access) | ADR 0038 favours hubs with references over agent fleets; the `browser` agent of `tomorrow-ui` does the fresh-context walk |
| Usability testing with real users, research plans | `product-framing` (discovery); heuristics-nielsen.md §1 says when to suggest a five-user test |
| Internationalisation (translations, right-to-left layouts) | Research pending (section 6, W6); ux-writing.md §9 keeps strings translatable |
| Legal advice on conformance statements | Out of scope; wcag22-aa.md §9 gives the frame, not advice |
