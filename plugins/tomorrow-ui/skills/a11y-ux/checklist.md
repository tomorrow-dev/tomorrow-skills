# Done: a11y-ux

- [ ] The audit ran after the last edit on every changed page and state, with 0 Critical and 0 Serious: `scripts/audit-a11y.sh <url-or-html>...` exits 0 and its last line reads `PASS: 0 Critical, 0 Serious`. Exit 2 or 3 is unassessed, never a pass.
- [ ] Every Moderate and Minor violation is fixed or ticketed with an owner: manual, from the script's listing.
- [ ] No click handler on a non-interactive element: `git diff <base> | grep -nE '^\+.*<(div|span|li|img|tr|td|p)[^>]*on(Click|click|KeyDown|keydown)='` is empty, or each hit has a native control inside.
- [ ] No focus outline removed without a replacement: `git diff <base> | grep -nE '^\+.*outline: *(none|0)'` hits only rules paired with a `:focus-visible` style.
- [ ] No positive tabindex: `git diff <base> | grep -nE '^\+.*tabindex="?[1-9]'` is empty (React: `tabIndex={[1-9]`).
- [ ] Every new input has a visible label, and placeholders are not labels: `git diff <base> | grep -nE '^\+.*<input'` reviewed against a `<label for>` or wrapping label; the audit's `label` rule is clean.
- [ ] Error messages sit next to their field with `aria-invalid` and `aria-describedby`, and focus moves to the first error: `git diff <base> | grep -nE 'aria-invalid|aria-describedby'` shows them on each validated field; manual check of the focus move.
- [ ] No paste blocked, no `autocomplete="off"` on personal data, no submit disabled up front: `git diff <base> | grep -nE 'onpaste|autocomplete="off"|type="submit"[^>]*disabled'` is empty.
- [ ] Each dialog moves focus in, traps it, closes on Escape and returns focus to its opener: a keyboard test per dialog (`apg-patterns.md` section 11) passes, or manual, untested.
- [ ] Each composite widget (tabs, menu, listbox, combobox, grid) follows its APG keyboard contract: manual keyboard walk, or a keyboard test.
- [ ] Toasts and async results are announced: `grep -rnE 'role="(status|alert)"|aria-live'` on the changed components; manual.
- [ ] Reflow at 320px and 200% zoom, forced colors and reduced motion checked: manual, each marked done or "manual, untested".
- [ ] A screen reader pass on the changed flow, naming the pair used (NVDA and Firefox, VoiceOver and Safari, TalkBack and Chrome): manual, or "manual, untested".
- [ ] Buttons name their action, links make sense alone, errors say how to fix: `git diff <base> | grep -nE '>(OK|Submit|Click here|here|More)<|Something went wrong|Invalid input'` is empty or each hit is justified.
- [ ] A heuristic review lists each finding with its heuristic, a severity 0-4, a location and a fix, and no severity 3 or 4 remains open: manual.
- [ ] The report says which passes were manual and untested, and never calls an automated pass "accessible" or "compliant": manual.
