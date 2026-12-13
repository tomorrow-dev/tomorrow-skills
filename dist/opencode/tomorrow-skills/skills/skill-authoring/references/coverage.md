# Coverage: skill-authoring

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 3.1, 4.16 and 5)
to the reference that holds it.

| Practice | Where |
|---|---|
| Name `[a-z0-9-]{1,64}`, equal to the folder; description ≤ 1024 characters | structure.md, `validate` |
| Body under 500 lines, house target about 100 | structure.md, `validate` (120) |
| References one level deep, table of contents above 300 lines, reading condition on every link | structure.md, `validate` |
| Three loading levels (metadata, core, references) | structure.md |
| Hub-and-spoke description: action, signals, "Not for" | triggers.md |
| Trigger evals: realistic queries, 3 runs, held-out split, at most 5 rounds, 0.8 / 0.2 | triggers.md, evals.md, `eval --triggers` |
| Behaviour evals with and without the skill, programmatic graders first | evals.md, `eval --behaviour` |
| Remove assertions that do not discriminate; saturated evals become regressions | evals.md |
| Snapshot before iterating, compare with the previous version | maintenance.md |
| Scripts as oracle: exit codes, missing tools skipped, pinned versions | scripts.md |
| `allowed-tools` and `compatibility` on hubs with scripts | scripts.md |
| Done checklist, each line tied to a command or "manual" | checklists.md |
| Rationalisation tables and red flags, pressure evals | writing.md, evals.md |
| Iron laws, reasons instead of capitals, no imposed template | writing.md |
| Provider and harness agnostic core; harness overlays | portability.md |
| Fresh context for review | anti-patterns.md, portability.md |
| Versioned facts with dates | structure.md, maintenance.md |
| Shared stack references (`stacks:`) | structure.md |
| Usage telemetry to spot dead skills | maintenance.md |
| Build idempotent across harnesses | Left out: a property of this repository's build, tested by `test-build.sh`, not advice for authors |
