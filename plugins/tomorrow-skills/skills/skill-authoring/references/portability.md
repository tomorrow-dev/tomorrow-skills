# Portability: any agent, any provider

Read when a skill mentions a tool, a model or a harness, or before shipping to a new harness.

Sources: Agent Skills specification (agentskills.io, adopted by Claude Code, Codex, opencode, Cursor, Gemini
CLI and others by 2025-12), AGENTS.md (agents.md), Tomorrow Skills ADR 0035 and ADR 0038.

## Write for the lowest common reader

- Name commands and files, not tools: "run the test suite (`pnpm test`)", not a harness's tool name.
- "A subagent in a fresh context" for independent review. Where a harness has none, a new headless session
  of the same agent (`tomorrow-skills review`) does the job.
- "The tracker", "the project's check command", never a vendor product, unless the skill is about that
  product.
- No model name, no provider feature (prompt caching, thinking budgets) in the core. An LLM-app skill may
  cover them in a reference, side by side for each provider.
- Plain markdown only. Some harnesses render no HTML and run no front-matter hooks.

## Harness overlays

What one harness alone offers goes into `harness/<harness>.md`: its tools, its config keys, its hooks. The
build appends it to that harness's package only. Tomorrow Code reads `harness/tmrw.md`: its router, its
Ticket, Verify and Review tools, and the `tomorrow.*` fields. An overlay adds shortcuts; the core must
still work without it.

## Prove it

Run the evals on at least two agents of different providers (`tomorrow-skills eval <skill> --harness <h>`,
or any agent CLI through `TOMORROW_SKILLS_AGENT_CMD`). A gap between providers usually means the core
leans on one model's habits: state the expectation instead.
