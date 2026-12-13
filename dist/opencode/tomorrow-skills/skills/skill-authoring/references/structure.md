# Structure: three levels of loading

Read when laying out a new skill or splitting one that grew too long.

Sources: Agent Skills specification (agentskills.io, 2025-12), Anthropic engineering post "Equipping agents
for the real world with Agent Skills" (2025-10), Tomorrow Skills ADR 0038.

## Levels

| Level | What | Loaded | Budget |
|---|---|---|---|
| 1 | `name` + `description` | every turn, by every agent | about 100 tokens |
| 2 | the `SKILL.md` body, the core | when the skill is chosen or injected | under 2k tokens, about 100 lines |
| 3 | `references/`, `scripts/`, assets | on demand, when the core says so | no fixed limit |

## Layout

```
<name>/
  SKILL.md              frontmatter + core
  references/*.md       one topic each, one level deep, linked from the core with a reading condition
  scripts/              executable, --help, explicit exit codes, a test each; skip a missing tool cleanly
  checklist.md          done criteria, each paired with a command, a grep or "manual"
  harness/<harness>.md  optional: what one harness alone offers
  evals/evals.json      behaviour evals
  evals/triggers.json   trigger evals
```

## Frontmatter

- `name`: lowercase words and hyphens, 64 characters at most, equal to the folder name.
- `description`: 1024 characters at most.
- In Tomorrow Skills: `invocation: auto|explicit`, and `stacks: [...]` to pull shared stack references. The
  build turns these into each harness's own keys.

## What belongs in the core

Rules with their reasons, the iron laws, completion criteria, and a symptom → reference table. How to
write them: [writing](writing.md). Examples,
catalogues, long edge-case lists, version tables and vendor detail go to references. A reference that is
read on most uses belongs in the core instead.

## Long references

A reference above about 300 lines opens with a table of contents, so the agent can jump to the part it
needs.

## References that age

Pin the tool and API versions a reference relies on, with the date you checked them. Re-read the source
before you change a pinned fact.
