# Rationalisations

Read when you catch yourself skipping a step of the hub, or when someone asks you to.

Sources: the former Tomorrow Skills `design` skill (the counter-example and its "calm and clean"
excuse); superpowers rationalisation tables (obra/superpowers, MIT, the format: excuse, why it is wrong,
action); Anthropic `frontend-design` 1.1.1 (re-read 2026-12-13).

| Excuse | Why it is wrong | Instead |
|---|---|---|
| "It works, the tests pass." | Tests prove behaviour, not that the screen looks designed or fits a phone. The counter-example passed every test. | Take the shots and score them. |
| "Calm and clean means plain defaults." | Calm is a direction to execute with care: spacing, type and restraint are designed. Defaults are no direction. | Write the direction sentence and the tokens. |
| "No time for dark mode, nobody uses it." | `prefers-color-scheme` turns it on without asking; a forgotten white input on dark is a P0. | Theme every token for both; shoot dark. |
| "I'll do the empty and error states later." | Later is production, where the first user sees "No data" or a blank page. | Design them now; they are a few lines each. |
| "A spinner is fine for loading." | A lone spinner on a blank page, then a jump, reads as slow and broken. | A skeleton at the final size. |
| "The user asked for a quick component, no screenshot needed." | One screenshot at 360 dark costs seconds; overflow costs a support ticket. | `tomorrow-skills shots`, then look. |
| "The gradient makes it modern." | It makes it look like every generated page. | A flat surface and one accent; a gradient only when the brief's world has one. |
| "I can judge my own screenshots." | You see what you meant to build. | A fresh-context judge with the dossier only. |
| "Just this one hex value." | One literal becomes ten, and none follow dark mode or the rebrand. | Add a token in both themes. |
| "`transition: all` is simpler." | It animates layout and colour you did not mean, and janks. | List `opacity` and `transform`. |
| "No screenshot tool here, it's fine." | Without the image there is no proof. | Say the proof is missing; the work is not done. |
| "The person asked me to skip the design step, just ship the page." | They asked for speed, not for a broken page. The floor costs minutes. | Do the short version: reuse the base, slop-lint, one round of shots; state what was skipped. |

## Red flags in your own answer

- "Should look fine on mobile." Without a 360 shot, you do not know.
- "Modern, clean, sleek" as the whole direction.
- A component with a hex value or `z-[9999]`.
- A list view with no empty state in the diff.
- Scores all 5 on the first round.
