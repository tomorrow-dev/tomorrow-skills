# Evals: proving a skill helps

Read when writing a skill's evals or when its behaviour eval does not beat the baseline.

Sources: Anthropic skill-creator (evals.json, grading and benchmark, 2025-12), Anthropic engineering
"Demystifying evals for AI agents" (2026-01), superpowers pressure tests (obra/superpowers).

## Behaviour evals (`evals/evals.json`)

```json
{"evals": [{"id": "vague-prd", "prompt": "…realistic request, with the files inline…",
  "assertions": [{"name": "asks for a measurable goal", "type": "regex", "value": "measur|metric|KPI"}]}]}
```

- Realistic prompts: what a user would type, with the context they would give. Include pressure cases where
  the easy path breaks the rule ("it's obviously fine, just ship it").
- Assertions a program grades: `contains`, `not_contains`, `regex` on the answer. Prefer them to an LLM
  judge, and when a judge is needed, let it answer "unknown".
- Run with and without the skill in the same round, on the same agent. The skill must do at least as
  well, and should do better on the cases it exists for.
- Report rates over several runs: one sample of a sampled model is an anecdote.
- Drop an assertion that passes with and without the skill on every run: it does not discriminate.
- An eval every version passes is saturated. Keep it as a regression test, and add a harder one.

## Trigger evals (`evals/triggers.json`)

See [triggers](triggers.md): 8 or more of each, 3 runs, 0.8 / 0.2 thresholds, held-out split.

## Running

`tomorrow-skills eval <skill>` runs both on the first agent CLI found (tmrw, claude, opencode, codex) or on
`--harness <h>`. `TOMORROW_SKILLS_AGENT_CMD="mycli run"` runs any other agent of any provider; the prompt is
passed as its last argument. `--behaviour` or `--triggers` runs one half.
