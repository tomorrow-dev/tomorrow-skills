# Anti-patterns: what makes skills cost more than they give

Read when reviewing a skill, or before writing one in a domain that already has skills.

Sources: awesome-claude-code and awesome-cursorrules surveys (common failures of published rules,
2025-12), Anthropic skill-creator, obra/superpowers, Tomorrow Skills ADR 0035 (auto skills that slowed
sessions down).

| Anti-pattern | Cost | Fix |
|---|---|---|
| The encyclopedia: everything the model already knows, restated | Tokens on every load, and the useful rules get buried | Keep only what closes a measured gap |
| The vague description ("helps with databases") | Loads at random, or never | Action, signals, near-misses |
| Overlapping skills with similar descriptions | Wrong one loads, or both | One hub per domain, explicit "Not for" pointing at each other |
| Auto by default for heavy workflows | Every session pays for a rare benefit | Explicit, or prove the trigger |
| Everything in capitals, MUST everywhere | Nothing stands out, the agent argues around it | Reasons, plus three iron laws at most |
| An imposed answer template | Stilted output, lost nuance | Free answers unless a program reads them |
| Scripted branches for every case | Brittle, breaks on the first unforeseen case | Say what good looks like and leave the judgment |
| Vendor tool names in the core | Breaks on every other harness | Commands and files; overlays for the rest |
| No evals | Nobody knows if it helps or hurts | With and without, plus triggers |
| Facts without dates | Silently wrong a year later | Pin versions with the date checked |
| A skill that reviews its own output in the same context | Confirms its own mistakes | A fresh context for review |
| Deeply nested references | The agent stops before reaching them | One level, with reading conditions |
