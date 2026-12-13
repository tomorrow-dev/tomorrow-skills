---
name: skill-authoring
description: Write, restructure or evaluate an agent skill (a SKILL.md and its files) so that any agent of any provider loads it at the right moment and does measurably better with it. Use when creating a skill, changing a skill's description or triggers, splitting a long skill, or proving one works. Not for writing a project's instruction file (CLAUDE.md, AGENTS.md) or ordinary docs.
disable-model-invocation: true
---

# Writing a skill that earns its place

A skill is worth its cost only if an agent with it does better than the same agent without it, and it
loads when that matters and stays out otherwise. Write for a strong model that does not know your bar, your
reasons or your traps, then prove the difference.

## 1. Find the gap first

Run the task without any skill and note where the result falls short: a missed step, a weak default, a
wrong tool, a convention ignored. The skill holds what closes those gaps, and little else. What the model
already does well costs tokens and buries what matters.

Done when: you can name three or more concrete failures of the baseline that the skill will fix.

## 2. Write the description as the trigger

The description is the only part every agent reads on every turn. Start with the action, name the concrete
signals once (file globs, imports, intents, the user's words), then the near-misses with "Not for …". Keep it
under about 1024 characters. Details of [what makes a good trigger](references/triggers.md).

Done when: 8 or more requests that should load it and 8 or more near-misses that should not are written down in
`evals/triggers.json`.

## 3. Keep the core short, push the rest down

`SKILL.md` is the core: about 100 lines at most, the rules with their reasons, the iron laws if any, and a
table that sends each situation to a reference file with the condition for reading it. A harness may inject
the core as-is, so every line pays rent. Layout, spec and limits: [structure](references/structure.md).

- Explain why. A rule with its reason survives the case it did not foresee. Iron laws, rationalisation
  tables and red flags: [writing](references/writing.md).
- Leave the judgment: say what good looks like and what a mistake costs. Do not script every branch.
- Scripts for anything deterministic (lint, audit, measurement): the agent runs them instead of
  re-deriving them, and their exit code is the oracle ([scripts](references/scripts.md)).
- A `checklist.md` pairs each done criterion with its proof ([checklists](references/checklists.md)).
- Cover the whole domain. `references/coverage.md` maps each known practice to where it lives.
- End each step on a completion criterion the agent can check.

Done when: the core is under the limit, and each reference is one level deep and linked with a reading
condition.

## 4. Stay provider and harness agnostic

The skill must read the same to any agent: no model or vendor tool name in the core, commands and files
instead. What one harness alone offers goes into a harness overlay. See
[portability](references/portability.md).

Done when: the core names no provider, model or harness-specific tool.

## 5. Prove it

Write behaviour evals: realistic prompts, each with assertions a program can grade. Run them with and
without the skill, on two providers if you can, then the trigger evals. Iterate on the description at most
five times against the training split, then confirm on held-out prompts. Method:
[evals](references/evals.md).

Done when: the behaviour evals beat the baseline, and the triggers reach 0.8 or more on positives and 0.2 or
less on near-misses. Otherwise the skill ships as explicit-only. Changing an existing skill:
[maintenance](references/maintenance.md); a review against common mistakes:
[anti-patterns](references/anti-patterns.md). Every line of [checklist.md](checklist.md) holds.
