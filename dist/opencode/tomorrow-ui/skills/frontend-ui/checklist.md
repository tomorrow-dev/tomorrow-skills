# Done: frontend-ui

- [ ] The design base was found and reused, or its absence stated: manual; `grep -rnE -- '--(color|background|primary|accent|radius)' --include='*.css' .` and `ls components/ui` show what exists.
- [ ] A new screen has its direction sentence and token plan (colours with dark values, type, spacing, motif) in the tokens file and the ticket or pull request: manual.
- [ ] No generated-design tell or token leak in the changed UI files: `scripts/slop-lint.sh $(git diff --name-only <base> | grep -E '\.(tsx|jsx|vue|svelte|astro|html|css|scss)$')` exits 0, and every `slop: allow` carries a reason (`git diff <base> | grep -n 'slop: allow'`).
- [ ] No raw native control visible (date, select, checkbox, radio, file, range, fieldset): manual, on the shots; `git diff <base> | grep -nE '^\+.*<(select|input[^>]*type="(date|checkbox|radio|file|range)")'` lists the candidates to check.
- [ ] Every view that loads data has its empty, loading (skeleton) and error state, each reachable: manual; `git diff <base> | grep -niE 'skeleton|empty|error|retry'` shows them in the diff.
- [ ] Animations use `transform` and `opacity` only, under 300ms, with a reduced-motion variant: `git diff <base> | grep -nE '^\+.*(transition|animation|@keyframes|motion\.)'` reviewed; `grep -rn 'prefers-reduced-motion\|useReducedMotion'` finds the variant.
- [ ] Screenshots at 360, 768 and 1440, light and dark, taken after the last edit and looked at: `tomorrow-skills shots <url> --full-page` exits 0; the shots are attached.
- [ ] No horizontal overflow and no target under 24px: `scripts/ui-check.sh <url>` exits 0, or exits 3 with the missing tool stated.
- [ ] The ten grid criteria at 4 or more after at most three rounds, or the ones below 4 named with a reason: manual, scores attached.
- [ ] A fresh-context judge scored the dossier (shots, brief, direction, references, grid) without the code: manual, its scores attached next to yours.
- [ ] Review findings carry `file:line`, reason, fix and P0-P3, and no P0 or P1 is left open without a ticket: manual.
- [ ] Next.js projects: images through `next/image`, internal links through `next/link`, fonts through `next/font`, metadata through the metadata API: `git diff <base> | grep -nE '^\+.*(<img |<a href="/|<head>)'` finds nothing.
