# Typography

Read when choosing fonts or a type scale, when text looks cramped, wide or flat, or when numbers jump
as they update.

Sources: Matthew Butterick, *Practical Typography* (practicaltypography.com, re-read 2026-12-13: body
size, line length 45-90 characters, line spacing 120-145%); Robert Bringhurst, *The Elements of
Typographic Style* (modular scales); Anthropic `frontend-design` 1.1.1 (one or two families, line length
under 80, re-read 2026-12-13); ibelick `baseline-ui` (`text-balance`, `text-pretty`, `tabular-nums`,
leave tracking alone, re-read 2026-12-13); Vercel Web Interface Guidelines (curly quotes, ellipsis
character, widows, re-read 2026-12-13); MDN `text-wrap` (baseline 2024, checked 2026-12-13).

## Contents

1. Families
2. The scale
3. Measure and leading
4. Wrapping
5. Numbers
6. Details
7. Loading fonts

## 1. Families

- One family, or two clearly distinct ones (a serif display with a sans body, a grotesque with a mono
  for code). Two similar sans faces look like a mistake.
- Choose for the subject, not by habit: a legal tool, a kids' app and a developer console do not share a
  voice. Inter or the system stack is fine when chosen (dense product UI), not as the unexamined default.
- Roles in tokens: `--font-display`, `--font-body`, `--font-mono`. Weights you load are the weights you
  use: typically 400, 500 or 600, 700.
- Monospace for code and for figures that must align when tabular numbers are not available; not as
  decoration on small labels.

## 2. The scale

- A modular scale (ratio 1.2 for dense UI, 1.25 to 1.333 for content, larger for editorial) from a base
  of 16px (14px only for dense tables and secondary UI). Five to seven steps are enough: caption, small,
  body, large, h3, h2, h1 or display.
- Hierarchy through size, weight and colour together; one thing reads first. Never more than three
  levels visible in one card.
- Fluid display sizes with `clamp()`: `font-size: clamp(2rem, 1.2rem + 3vw, 3.5rem)`. Body text stays
  fixed; it must not shrink below 16px on phones (inputs below 16px also zoom on iOS).
- Keep `letter-spacing` at the font's default for body; tighten large display sizes slightly (-0.01 to
  -0.02em); track out only small caps-style labels, and only when they carry meaning.

## 3. Measure and leading

- Body measure about 65 characters (45 to 75 is comfortable; `max-width: 65ch`). Longer lines lose the
  eye on the return; shorter ones chop the text.
- Line height 1.5 for body sans, slightly more for serif body and long lines, 1.1 to 1.25 for headings.
- Paragraph spacing from the spacing scale, not `<br>`; headings closer to the text they introduce than
  to the text before.

## 4. Wrapping

- `text-wrap: balance` on headings and short titles (balanced lines, no lone word); `text-wrap: pretty`
  on body paragraphs (avoids a one-word last line). Tailwind: `text-balance`, `text-pretty`.
- Dense UI: `truncate` or `line-clamp-*` with the full text reachable (title attribute, tooltip, detail
  view). Never truncate what the user needs to decide.
- Glue terms that must not split with `&nbsp;` (numbers and units: `10&nbsp;kg`, `14&nbsp;Dec`).
- `overflow-wrap: anywhere` on user content (long URLs, emails, ids) so it cannot break the layout.

## 5. Numbers

- `font-variant-numeric: tabular-nums` (Tailwind `tabular-nums`) for columns, prices, timers, counters,
  anything that updates or compares; proportional figures in running text.
- Right-align numeric columns; same decimal count within a column.
- Format through `Intl.NumberFormat` and `Intl.DateTimeFormat` with the user's locale, never by string
  concatenation ([interaction](interaction.md)).

## 6. Details

- Curly quotes and apostrophes (“ ” ’), the ellipsis character `…`, en dash for ranges (14–21 Feb).
- Sentence case for headings and buttons unless the brand says otherwise; all caps only for short
  labels with a reason.
- Underline links in running text; colour alone is not enough.
- `translate="no"` on brand names and code tokens.

## 7. Loading fonts

- Self-host or use the framework's loader (`next/font`, in `stack-nextjs-ui.md`) so the
  font ships with the app, without a third-party request, with `font-display: swap` and a metric-matched
  fallback (`size-adjust`) to avoid layout shift.
- Subset to the scripts you need (`unicode-range`), limit variable axes, preload only the face used for
  above-the-fold text.
