---
id: 0038
title: Domain hubs, measured auto-invocation, shared stacks and skill evals
status: accepted
supersedes: the auto-invocation rule of skill-writing.md (ADR 0035 point 12); the rest of ADR 0035 stands
---

## Context

Tomorrow Skills should cover the whole software lifecycle (product, design, code, ops, security, go-to-market)
well enough to replace the third-party skills users install next to it: superpowers, frontend-design, glow-up,
seo-* and the like. The measure is speed to professional-quality results, today and over time, without the
user typing commands and without paying context for skills that do not apply.

Today there are 16 core skills and 5 one-skill modules. Only `commit` and `verify` are auto. ADR 0035 banned
other auto skills because they slowed sessions down. The research in
[`docs/research/skills-veille-2026-12.md`](../../research/skills-veille-2026-12.md) proposes 24 hubs.

Tomorrow Code is moving the same way (its ADR 0025): a local router suggests 0 to 3 skills per turn and
injects the core of the best match itself, and the tool spec keeps only a short index.

## Decision

1. **24 domain hubs** replace the current skills, as listed in section 3.2 of the research. Current skills
   merge into them (section 3.3). Explicit workflows (`retro`, `status`, `ready`, `triage`) become
   references. `tomorrow-org` stays a separate explicit module. New modules: `tomorrow-product`,
   `tomorrow-data`, `tomorrow-llm`, `tomorrow-mobile`, `tomorrow-gtm`.
2. **Hub layout**:
   - `SKILL.md` is the core: about 100 lines at most, under 2k tokens, written to be injected as-is by a
     harness router (Tomorrow Code ADR 0025);
   - `references/*.md`, each linked from the core with a reading condition, one level deep;
   - `scripts/` that act as the oracle;
   - `checklist.md` with the done criteria, each tied to a command or a grep;
   - `evals/evals.json` and `evals/triggers.json`.
3. **Measured auto-invocation** replaces the ban. A hub ships `invocation: auto` only if its description
   names concrete signals (globs, imports, intents) and near-miss exclusions, and its trigger eval scores at
   least 0.8 on positives and at most 0.2 on near-misses (held-out split, 3 runs). Otherwise it ships
   `explicit`.
4. **Shared stack references**: one source per stack in `src/_stacks/<stack>.md`. A hub declares
   `stacks: [...]`, and the build copies the relevant sections into `references/stack-<stack>.md`. Every
   reference pins tool and API versions with a date.
5. **Evals are part of the build**:
   - `tomorrow-skills eval <hub>` runs the behaviour evals with and without the hub, and the trigger evals;
   - `validate-skill.sh` checks names, lengths, links, reference depth and capital-letter emphasis;
   - `check` fails on a hub without evals.
6. **Provider and harness agnostic.** A hub assumes no model, provider or harness. It reads with any agent
   that loads a markdown skill: Tomorrow Code, Claude Code, Codex, opencode, Cursor, Gemini CLI, and models
   from Anthropic, OpenAI, Google, open weights and others. The core names commands and files, never a tool
   or model name. Harness specifics live in an optional `harness/<harness>.md` that the build appends
   to that harness's package only. Tomorrow Code gets the richest one: its router, Ticket, Verify and Review
   tools, and `tomorrow.*` fields. Evals run on any agent CLI (`--harness`, or `TOMORROW_SKILLS_AGENT_CMD`),
   and a hub is proven on at least two providers before a release.
7. **Complete, not long.** A hub covers its whole domain: every practice the research lists for it, every
   stack it names, every common failure. Depth goes into references, so the core stays short. Each hub keeps a
   `references/coverage.md` that maps each practice of its research section to the reference holding it, or
   gives the reason it was left out. A hub with an unmapped practice is not done.
8. **Sources before writing**: a reference cites the sources it distils. Sources marked "not re-read" in the
   research are re-read before their reference is written. `maintenance` and `privacy` wait for their
   research.

## Consequences

- One batch per hub, in the order of the backlog: tooling and `skill-authoring` first, then `verify`, `work`,
  `commit`, and so on.
- Descriptions get longer and more numerous. Tomorrow Code's router absorbs that. On Claude Code and Codex,
  the measured trigger budget is the only guard.
- The iron laws, harness-neutral wording and fresh-context review of ADR 0035 do not change.
- Third-party skills can be uninstalled once their hub ships. The research lists which hub covers each one.
