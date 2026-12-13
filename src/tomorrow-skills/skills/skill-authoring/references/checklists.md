# Checklists: done criteria a reviewer can verify

Read when writing a skill's `checklist.md`.

Sources: addyosmani agent-skills (checklist lines tied to commands, untested items marked manual, 2025-12),
Tomorrow Skills `verify` skill (claims and evidence).

## Each line is a claim and its proof

```
- [ ] Every table has row-level security: `psql -f scripts/check-rls.sql` prints 0 rows.
- [ ] Screenshots at 390, 768 and 1440 px in light and dark: `tomorrow-skills shots <url>`.
- [ ] The empty state reads well to a first-time user: manual.
```

- Pair each claim with a command, a grep or "manual". "Manual" is honest. A claim marked verified that
  nobody checked is worse than no claim.
- One fact per line, so a failure points at one thing.
- Order lines by cost: cheap automatic checks first.
- Cover the domain's usual failures, not only the happy path: the checklist is where completeness is
  enforced.

## How it is used

The `verify` skill reads the active hub's checklist before the agent says it is done, runs every command
line, and reports the manual lines as not verified.
