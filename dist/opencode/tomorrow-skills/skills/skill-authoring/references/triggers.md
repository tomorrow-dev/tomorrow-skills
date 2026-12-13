# Triggers: getting loaded at the right moment

Read when writing or changing a skill's description, or when a trigger eval fails.

Sources: the Agent Skills specification (agentskills.io, 2025-12), Anthropic's skill-creator and its
description-optimisation loop (github.com/anthropics/skills, 2025-12), Supabase and claude-seo descriptions
(hub-and-spoke).

## Shape of a description

1. **Action first**: "Audit…", "Write…", "Migrate…". The agent matches intent, not topic labels.
2. **Concrete signals, once each**: file patterns (`*.tf`, `supabase/migrations/`), imports (`from anthropic`),
   the user's words in both languages they use ("ça marche pas", "slow page"), states ("a test fails").
3. **Near-misses**: "Not for …" names what sits next door and belongs to another skill. Without it, a broad
   skill eats its neighbours.
4. **No body summary**: the steps belong in the core, read only once the skill is loaded.

## Under-triggering beats over-triggering, until it does not

Models tend to under-load skills, so a description may lean a little pushy. Over-triggering is worse in the
long run: every false load costs context and dilutes the method. Measure both sides instead of guessing.

## Measuring

- `evals/triggers.json`: `should_trigger` (8-10 realistic requests, some indirect) and `should_not_trigger`
  (8-10 near-misses that share words with the skill but need another one).
- Split them 60/40 into training and held-out prompts. Change the description against the training prompts
  only, at most five rounds, then report the held-out score.
- Run each prompt three times. One run says little about a sampled model.
- Pass: 0.8 or more on positives, 0.2 or less on near-misses, with every skill's description in view
  (`tomorrow-skills eval <skill> --triggers` does this). Below that, the skill ships explicit-only.

## Explicit on purpose

Rare, heavy or meta workflows (a launch, a multi-repository change, writing skills) are better called by
name: an auto trigger would cost every session for a rare benefit.
