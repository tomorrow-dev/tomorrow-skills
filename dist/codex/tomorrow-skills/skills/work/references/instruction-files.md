# Instruction files

Read when writing, trimming or following a project's instruction file (AGENTS.md, CLAUDE.md, GEMINI.md,
`.cursor/rules`, CONTRIBUTING for agents).

Sources: agents.md specification <https://agents.md/> (2025-12, re-read 2026-12); Anthropic, Claude Code memory and best
practices <https://code.claude.com/docs/en/best-practices> (keep it concise, prune what the model already does; 2025-12); OpenAI Codex AGENTS.md discovery
(nearest file wins; 2025-11); research `skills-veille-2026-12.md` §4.1.

## 1. What goes in

Only what the code cannot tell an agent:

- **Commands**: build, test one file, the full check, lint, how to run the app.
- **A code map**: where each kind of thing lives, a line each.
- **Traps**: what bit someone and is not derivable from reading the code (a generated folder, a version that
  must not be bumped by hand, a service that needs a local env var).

What does not: history, post-mortems, progress (they go in `docs/`), style the linter enforces, rules the
agent already follows, long prose.

## 2. How to write it

- Short: about 80 lines; past that, agents skim and miss the trap that mattered.
- A check to pass rather than an exhortation: "`npm run check` exits 0" beats "write clean code".
- No capital-letter emphasis outside the three iron laws; shouting everything makes nothing stand out.
- Nearest file wins: a subdirectory may carry its own for local commands.
- One source of truth: if both AGENTS.md and CLAUDE.md exist, one points to the other.

## 3. Following one

The project's instruction file and its rules win over any hub, this one included. Read it first (reading.md).
When it contradicts what you see in the code, say so instead of guessing which is right.

## Red flags

- A file of 300 lines with a changelog section.
- "IMPORTANT", "MUST", "NEVER" on every other line.
- Commands that no longer exist in the manifest.

## Done

The file names its commands, a map and its traps, stays near 80 lines, and every command in it runs.
