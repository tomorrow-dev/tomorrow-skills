# Maintenance: keeping a skill true over time

Read when changing an existing skill, when a pinned version ages, or when a skill seems to have stopped
helping.

Sources: Anthropic skill-creator (snapshot before iterating, benchmark against the previous version,
2025-12), Anthropic engineering "Demystifying evals for AI agents" (saturation, 2026-01), Tomorrow Skills
ADR 0038.

## Before you change it

- Snapshot the current version (a git commit is enough), then run its evals. Compare the new version against
  the old one as well as against no skill. A change can beat the baseline and still lose to its predecessor.
- Change one thing per round: the description, a rule or a reference. Several at once hide which one helped.

## Signals that a skill needs work

- Its behaviour evals pass with or without it: the models caught up. Cut what they now do alone.
- Its trigger score drifted after other skills were added: descriptions now overlap. Sharpen the near-misses
  on both sides.
- Usage data (`/skill-doctor` in Tomorrow Code, invocation logs elsewhere) shows it never loads, or loads
  and is not followed.
- A pinned version is more than six months old: re-read the source and update the reference with the
  new date.

## Retiring

Remove a skill that no longer beats the baseline, or fold it into a reference of its hub. Leave a line in
the changelog. Users rely on its name, so the hub's description should still catch what it used to.
