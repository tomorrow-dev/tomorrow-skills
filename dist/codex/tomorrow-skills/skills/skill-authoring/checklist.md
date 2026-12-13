# Done: skill-authoring

- [ ] The skill passes validation: `tomorrow-skills validate <name>` exits 0 (name, description length, core size, links, one level of references, no shouting, checklist and evals present).
- [ ] The behaviour evals beat or match the baseline: `tomorrow-skills eval <name> --behaviour` exits 0.
- [ ] The triggers reach 0.8 / 0.2, or the skill is `invocation: explicit`: `tomorrow-skills eval <name> --triggers`.
- [ ] The core names no provider, model or harness tool: `grep -nE 'Claude|GPT|Gemini|Anthropic|OpenAI|ToolSearch' SKILL.md` finds nothing outside harness/.
- [ ] Each reference names its sources and dates its versions: `grep -L '^Sources:' references/*.md` finds nothing.
- [ ] The evals ran on two providers before the release: manual.
