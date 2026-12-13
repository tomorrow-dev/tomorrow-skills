# Running an accessibility audit

Read when running `scripts/audit-a11y.sh`, reading an axe or pa11y report, triaging violations, or doing
the manual keyboard, zoom, forced-colors and screen reader passes.

Sources: Deque, axe-core 4.14 rule descriptions and impact levels (github.com/dequelabs/axe-core, release
4.14.1 2026-11-24) and `@axe-core/cli` README (github.com/dequelabs/axe-core-npm, 2026-12); pa11y 10.0.0
README (github.com/pa11y/pa11y, release 2026-08-28: Node.js 22.13+, runners `axe` and `htmlcs`, exit
code 2 on issues at `--level`; it bundles axe-core 4.13); Deque, "The Automated Accessibility Coverage Report" (2021: axe finds
about 57% of issues by volume on real audits); GOV.UK, "What we found when we tested
tools on the world's least-accessible webpage" (2017); WebAIM, "Screen Reader User Survey #10" (2024);
addyosmani/agent-skills `accessibility-engineering` and Community-Access/accessibility-agents (read
2026-12) for the triage and "manual, never verified" rule.

## Contents

1. The script
2. Reading the result and triage
3. What automation cannot see
4. The manual passes
5. Automated checks in the project
6. Reporting

## 1. The script

```sh
scripts/audit-a11y.sh http://localhost:3000/signup http://localhost:3000/checkout
scripts/audit-a11y.sh --out a11y-reports dist/index.html   # a static file is turned into a file:// URL
```

- Pinned: `@axe-core/cli@4.14.1` with the tags `wcag2a,wcag2aa,wcag21a,wcag21aa,wcag22aa`, and
  `pa11y@10.0.0` with both runners (`axe` and `htmlcs`, standard `WCAG2AA`). Pinning keeps results
  comparable between runs: a new axe release adds rules and changes counts.
- Both JSON reports land in `a11y-reports/` (`axe-<page>.json`, `pa11y-<page>.json`, with their logs).
  Ignore that folder in git, attach it to the pull request if useful.
- Exit 0: no Critical or Serious in axe and no pa11y error. Exit 1: some. **Exit 2: a report is missing
  or unreadable**, so the audit did not happen; never read it as a pass. Exit 3: `npx` or `jq` missing,
  unassessed. Exit 64: usage.
- axe drives Chrome through ChromeDriver; when they do not match, the axe report is missing (exit 2) and
  the log says so. Fix: `npx browser-driver-manager install chrome`, then set `CHROMEDRIVER_PATH` to the
  driver it installed. pa11y brings its own browser through Puppeteer.
- Audit each state, not only the page at rest: open the dialog, trigger the errors, fill the list. Use a
  test page or an end-to-end test (section 5) for states a URL cannot reach.

## 2. Reading the result and triage

axe impacts:

| Impact | Typical rules | Bar |
|---|---|---|
| Critical | missing form label, button or link with no name, `aria-hidden` on focusable, image without `alt` in a link | Blocks done |
| Serious | colour contrast, `html-has-lang`, invalid ARIA attribute values, `nested-interactive`, list structure | Blocks done |
| Moderate | heading order, landmark regions, `region`, duplicate ids referenced | Fix or ticket with an owner |
| Minor | redundant roles, `meta-viewport` scale hints | Fix when touching the code |

- pa11y "error" with the axe runner maps Critical and Serious; with `htmlcs` it is a failing WCAG
  technique (`WCAG2AA.Principle1.Guideline1_3.1_3_1.F68` is an unlabelled field). Both tools overlap:
  one problem may appear twice; fix the cause once.
- axe `incomplete` ("needs review") items are not passes: contrast over images or gradients, text in
  pseudo-elements. Check each by hand; the script prints how many.
- Each violation is verified before fixing: inspect the element; a false positive is noted with a reason,
  never silenced globally. Disabling an axe rule for the whole app needs a written reason in the config.
- Fix the root cause, usually the component, not each page: one missing label in a shared `<Input>`
  appears on forty pages.
- After fixing, run the script again and quote its final line.

## 3. What automation cannot see

Tools check what is in the DOM at that moment. They do not know:

- whether a `<div onClick>` is meant to be a button (nothing flags a clickable div with text);
- focus order, focus traps, or whether focus returns to the opener when a modal closes;
- whether the `alt` text, the label or the error message is meaningful ("image", "field", "error");
- whether keyboard operation works at all (key handlers, Escape, arrows);
- reading order versus visual order, reflow at 320px, zoom, forced colors, motion;
- whether a live region announces, and whether a toast lasts long enough;
- whether the language is plain and the flow understandable.

The faulty fixtures in this hub's evals show it: an unlabelled input fails both tools, while a modal that
never returns focus and a `div` used as a button pass them clean.

## 4. The manual passes

What was not done is written down as **"manual, untested"** with the reason, never reported as verified.

1. **Keyboard walk** (every change with interaction): unplug the mouse. Tab through the page: is every
   control reached, in a sensible order, with a visible focus that is never hidden? Operate each widget
   per its APG contract (`apg-patterns.md`). Open and close each dialog: focus in, trapped, Escape closes,
   focus back on the opener. Done when the walk was completed with no lost focus and no trap.
2. **Zoom and reflow**: 200% browser zoom on a 1280px window, and a 320px wide viewport: no horizontal
   scroll, no clipped or overlapping text, sticky bars that leave room.
3. **Text spacing**: apply the 1.4.12 bookmarklet or CSS (line-height 1.5, letter-spacing 0.12em,
   word-spacing 0.16em, paragraph spacing 2em): no clipped text.
4. **Forced colors**: DevTools, Rendering, "Emulate CSS media feature forced-colors: active". Focus
   rings, borders, icons and selected states still visible.
5. **Reduced motion**: emulate `prefers-reduced-motion: reduce`; large motion is gone.
6. **Screen reader** on the changed flow, with a named pair: NVDA with Firefox or Chrome on Windows,
   VoiceOver with Safari on macOS and iOS, TalkBack with Chrome on Android. Navigate by headings,
   landmarks, form fields and links; complete the task; listen for names, roles, states, errors and
   announcements. Name the pair in the report.
7. **Content**: each `alt`, label, link text and error read out of context makes sense (`ux-writing.md`).

Where the session cannot run a browser or assistive technology, say which passes were left manual.

## 5. Automated checks in the project

- **In end-to-end tests**: `@axe-core/playwright` 4.14 (2026-12) on each key state, failing on Critical
  and Serious:

  ```ts
  import AxeBuilder from '@axe-core/playwright';
  const results = await new AxeBuilder({ page })
    .withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'])
    .analyze();
  expect(results.violations.filter(v => ['critical', 'serious'].includes(v.impact ?? ''))).toEqual([]);
  ```

  Plus the keyboard test of `apg-patterns.md` section 11 for each dialog and composite widget.
- **In component tests**: `jest-axe` 11 or `vitest-axe` on rendered components (no layout, so no contrast
  or reflow results), and Testing Library queries by role and label: a component you cannot find with
  `getByRole('button', { name: 'Save' })` has a naming problem.
- **In the editor and lint**: `eslint-plugin-jsx-a11y` 6.10 (`recommended` or `strict`), the Vue and
  Svelte equivalents (`eslint-plugin-vuejs-accessibility`, Svelte's compiler a11y warnings), `axe Linter`
  or `@axe-core/react` 4.14 in development.
- In CI: the end-to-end axe checks run with the other end-to-end tests (`ci-cd` sets up the pipeline).

## 6. Reporting

State, in a few lines: the pages and states audited, the script's final line (Critical and Serious
counts), what was fixed, what remains (Moderate and Minor with tickets), and the manual passes done (with
the screen reader pair) and those left "manual, untested". A clean axe run is never called "accessible"
or "WCAG compliant": it is "0 Critical and 0 Serious on these pages, manual passes as listed".
