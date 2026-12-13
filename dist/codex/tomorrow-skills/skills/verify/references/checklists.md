# Running the active hub's checklist

Read when another hub guided the work (testing, frontend-ui, backend-data, security...) and it ships a
`checklist.md`.

Sources: research `docs/research/skills-veille-2026-12.md` section 5.4 (verify reads the active hub's
checklist, 2026-12), addyosmani agent-skills (each done line paired with a command, untested items
marked manual, 2025-12), Tomorrow Skills ADR 0038 point 2.

## Why

Each hub knows what "done" means in its domain: screenshots at three widths, RLS on every table, red
before green. `verify` does not repeat those rules; it runs them. The project check proves the code
builds; the hub checklist proves the domain's bar was met.

## Finding it

The checklist sits next to the hub's `SKILL.md`: `<skills dir>/<hub>/checklist.md`. The active hubs are
the ones loaded during the task. Several may apply; run each.

## Running it

- A line with a command or a grep: run it after the last edit, keep the result.
- A line marked `manual`: do it by hand if you can (open the page, read the log) and say what you saw;
  otherwise report it as not verified. Never tick a manual line on faith.
- A line that does not apply to this change: say so in a word, do not drop it silently.
- A failing line blocks "done" like a failing test.

## Reporting

Group what was proved, what failed, and what stays manual. A short line per item is enough.
