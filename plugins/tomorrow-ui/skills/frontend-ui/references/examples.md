# Before and after

Read to calibrate the scores of the review grid, or when a direction like "calm and clean" tempts you to
leave the defaults.

Sources: the former Tomorrow Skills `design` skill (`examples.md`, moved here, 2026-12). Each pair names
what was wrong, scored on the grid of [review](review.md), and what fixed it.

## A leave request form, "calm and clean direction" (the counter-example)

**Before.** One column, full width, every label the same size as the text. A date input showing
`mm/dd/yyyy` in the browser's grey box; a native `select` for the kind of leave; two bare radios in a
fieldset with its default groove border; a default blue submit button; no page title beyond the form's
heading; nothing on the side at desktop width. Dark mode leaves the inputs white. Criteria: "contrast AA".
Scores: hierarchy 2, alignment 3, spacing 2, contrast 4, consistency 2, states 1, raw native 1,
density 2, mobile 3, dark 1.

**After.** Direction announced: "quiet and paper-like: a warm off-white, one ink-blue accent, generous
16/24 rhythm, the date range as the hero of the form." A page title and a one-line purpose; the form at
560 px with a summary card beside it on desktop (days counted, balance left) that moves above the submit
on mobile. The two dates side by side in a styled range field with a picker dialog, shown as "Mon 14 Dec
→ Fri 18 Dec"; the kind as a styled select; full or half day as radio cards; one primary button and a
ghost "Cancel". Invalid range and loading balance designed. Dark theme designed with the tokens. Every
criterion at 4 or 5.

## A settings page

**Before.** Twenty checkboxes in a list, each a native box with a long label, Save at the bottom out of
sight. Scores: hierarchy 2, density 2, raw native 1, mobile 3.

**After.** Grouped in three sections with a heading and a line of explanation each; immediate settings as
switches that save on change with a quiet "Saved" confirmation, so no Save button; the two dangerous
settings apart at the end with a destructive button and a confirmation. Every criterion at 4 or more.

## A list that loads

**Before.** A spinner centred on a blank page, then a grid of identical cards with the same shadow, an
empty page that says "No data". Scores: states 2, consistency 3, hierarchy 3.

**After.** Rows instead of cards (the items are comparable), a skeleton in the rows' final shape, an empty
state that says what to do next with the action, an error that says what happened and offers a retry.

## A landing page that looked generated

**Before.** A purple-to-blue gradient hero with gradient text on one word of the headline, an all-caps
tracked eyebrow above every section heading, three identical rounded cards with an icon tile each,
"Get started →" on every button, fade-up on every section, Inter everywhere. slop-lint: `purple-gradient`,
`gradient-text`, `caps-eyebrow`, `arrow-cta`, `transition-all`. Scores: hierarchy 3, consistency 4,
the reviewer's note "could be any product".

**After.** Direction drawn from the subject (a tool for bakeries: flour, paper bags, morning light): a
warm neutral background, one deep-rye accent, a grotesque display paired with a readable serif body, the
hero showing the product's real order board instead of a stat block. Sections separated by space, no
eyebrows; features as a list with one screenshot, not cards; one orchestrated load moment, nothing on
scroll. slop-lint clean; the swap test fails with a competitor's name, as it should.
