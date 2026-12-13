# Scripts: checks the agent runs instead of re-deriving

Read when a skill asks the agent to measure, lint, audit or generate something deterministic.

Sources: Agent Skills specification (scripts/, allowed-tools, compatibility; agentskills.io, 2025-12),
trailofbits/skills (non-zero exit codes as an oracle), addyosmani agent-skills (checklists tied to
commands), akin-ozer `setup_tools` pattern (degrade cleanly when a tool is missing).

## When a script beats prose

- The result is deterministic (a lint, a size, a count, a schema check).
- The agent would otherwise write the same throwaway code every time.
- The output is bigger than what the agent needs: a script prints the verdict, not the data.

## Contract

- Executable, with a shebang and `--help`.
- Exit 0 on pass, 1 on a finding, 2 on a usage error. A missing input is a failure, never a silent pass.
- A tool that is not installed is reported and skipped ("hadolint not installed, skipped"). The script
  never installs it without asking.
- Plain-text output the agent can quote: one finding per line, `file:line: message`.
- Portable shell (POSIX or bash 3.2 plus GNU and BSD tools), or a language the target projects already
  have. No network access unless that is the script's purpose.
- A test for each script, run by the project's check.

## Declaring them

Name each script in the core with when to run it. Where the harness supports it, declare `allowed-tools`
for the commands it needs, and `compatibility` for what it requires (a runtime, a CLI).

## Pinning

Pin the versions of the tools a script calls (`npx axe-core@4.10`, `uvx squawk==1.4`). An unpinned tool
changes its verdict under you.
