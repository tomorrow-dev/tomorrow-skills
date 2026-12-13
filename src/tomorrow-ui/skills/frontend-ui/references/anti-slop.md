# Anti-slop: the tells of generated design

Read when building any screen without a strong existing base, when a review says "it looks generated" or
"ça fait template", and to interpret a `scripts/slop-lint.sh` finding.

Sources: Anthropic `frontend-design` 1.1.1 (re-read 2026-12-13: palettes, typographic defaults, template
chrome, the SaaS-card kit); Impeccable (re-read 2026-12-13: Inter everywhere, purple-to-blue gradients,
cards in cards, grey text on colour, an icon tile above every heading; its detector `npx impeccable
detect` exits 2 on findings); ibelick `baseline-ui` (re-read 2026-12-13: no purple or multicolour
gradients, no glow as the main affordance, one accent per view); Vercel Web Interface Guidelines
(github.com/vercel-labs/web-interface-guidelines, re-read 2026-12-13).

## Contents

1. Why it matters
2. The tells, their fix, their rule
3. Running slop-lint
4. What grep cannot see
5. When a tell is the right call

## 1. Why it matters

Generated interfaces converge on the same handful of defaults because they are the average of the web.
Users have learned to read them as "nobody cared": trust drops before the first click. A tell is not
wrong in itself; it is wrong when it was not chosen. Each one below has a cheaper, specific alternative.

## 2. The tells, their fix, their rule

| Tell | Instead | slop-lint rule |
|---|---|---|
| Purple, violet or indigo to blue or pink gradient, as background or button | A flat surface and one accent from the plan; a gradient only if the brief's world has one | `purple-gradient` |
| Gradient text (`bg-clip-text text-transparent`) on headlines | Weight, size and colour from the scale | `gradient-text` |
| Cream background with terracotta accent (around `#D97757`), or near-black with one acid accent | A palette drawn from the subject ([color-tokens](color-tokens.md)) | `terracotta-accent` |
| Tracked-out all-caps eyebrow above every heading | Let the heading stand; a label only when it carries meaning | `caps-eyebrow` |
| `→` appended to every button or link | The verb says where it goes: "View invoices" | `arrow-cta` |
| One family, Inter or the system default, for everything, by habit | A deliberate pairing ([typography](typography.md)); Inter is fine when chosen for a reason | `default-font` |
| Literal hex or arbitrary `[#…]` colours in components | Tokens only; hex lives in the tokens file | `raw-hex` |
| `transition: all`, `transition-all` | List the properties ([motion](motion.md)) | `transition-all` |
| `h-screen`, `100vh` on mobile layouts | `h-dvh`, `100dvh` | `vh-height` |
| `z-[9999]`, `z-index: 9999` | The z-index scale ([layout-spacing](layout-spacing.md)) | `magic-z-index` |
| `outline: none` with no `focus-visible` style on the same rule | A visible focus ring from the tokens | `focus-removed` |
| Lorem ipsum, "Feature 1", "John Doe" | Real or realistic content for the subject | `placeholder-copy` |

Tells grep cannot catch reliably, checked in review ([review](review.md)):

- Identical rounded cards with the same soft grey shadow and one radius on everything; cards nested in
  cards. Comparable items are rows; radii vary by level.
- A hero that is a big number, a small label, three stats and a gradient blob.
- An icon in a rounded-square tile above every heading; emoji as icons.
- One word of a headline in another colour, italic or bold.
- `01 / 02 / 03` numbering on content that is not a sequence.
- Meta strings joined by middle dots; "WORD — fragment" labels; monospace for small data labels.
- Fade-and-slide on every section, hover lift on every card.
- Grey text on a coloured background; glow as the main affordance.
- The broadsheet look (hairline rules, zero radius, dense columns) when the brief did not ask for it.
- Decorative borders, dividers and labels that carry no meaning.

## 3. Running slop-lint

```sh
scripts/slop-lint.sh                       # every tracked UI file
scripts/slop-lint.sh $(git diff --name-only main -- '*.tsx' '*.jsx' '*.vue' '*.svelte' '*.css' '*.scss' '*.html')
```

Output: `file:line: rule: text`, then `FAIL: n finding(s)` and exit 1, or `ok` and exit 0. Exit 64 on a
missing file. Tokens files (`:root`, `@theme`, `.dark` custom properties) are where hex belongs, so
custom-property definitions never count as `raw-hex`.

A deliberate exception carries its reason on the line: `/* slop: allow the brand gradient, DESIGN.md */`.
A reviewer reads every `slop: allow`.

## 4. What grep cannot see

slop-lint is line-based and fast; it misses what spans lines or needs rendering. Contrast, density,
hierarchy and the card kit need the screenshots and the grid of [review](review.md). For a rendered
check, Impeccable's detector (`npx impeccable detect <url>`) adds rules that need a page, such as tiny
text and low contrast; treat its findings like slop-lint's.

## 5. When a tell is the right call

The brief or `DESIGN.md` asks for it (a brand gradient, an editorial all-caps kicker), or the subject's
world uses it (a terminal tool in monospace). Then it is a choice: keep it, mark it `slop: allow` with the
reason, and make sure it is the motif, not decoration repeated everywhere.
