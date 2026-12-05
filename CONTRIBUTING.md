# Contributing to Tomorrow Skills

This page tells you how the repository is laid out, the checks a change must pass, and how to get a pull request
merged.

Before you start, read the [Code of Conduct](CODE_OF_CONDUCT.md). To report a vulnerability, follow
[SECURITY.md](SECURITY.md) instead of opening an issue.

## Where to talk

- **Questions and ideas:** the [tomorrow-dev discussions](https://github.com/orgs/tomorrow-dev/discussions). Talk
  about a large change there before you write it, so you do not build something that will not be merged.
- **Bugs and feature requests:** [issues](https://github.com/tomorrow-dev/tomorrow-skills/issues/new/choose),
  through the issue forms.

## What you need

`bash` 4 or newer, `git`, `jq`, and ShellCheck, installed or run through `uvx`. That is the whole toolchain: the CLI
and the build are Bash and jq.

## The repository

| Path | What it holds |
| --- | --- |
| `src/<plugin>/` | The one source: `plugin.json`, `skills/<name>/SKILL.md`, `agents/<name>.md`, `hooks/`, `opencode/`. Edit here. |
| `bin/tomorrow-skills`, `bin/lib/*.sh` | The CLI: the entry point dispatches, each module defines one domain. |
| `plugins/`, `.claude-plugin/marketplace.json`, `dist/` | The packages for Claude Code, opencode and Codex CLI. Generated: never edit by hand. |
| `docs/` | The user documentation. `docs/reference/` is generated: never edit by hand. |
| `docs/internal/` | The maintainers' notes: ADRs, the vision, the [skill style](docs/internal/skill-writing.md). |
| `docs/backlog.md` | This repository's tracker. |
| `tests/test-*.sh` | One test file per domain, on throwaway git repositories (`tests/lib.sh`). |

## Make a change

1. After any change under `src/` or `bin/`, regenerate the packages and the reference, and commit them with the
   change:

   ```sh
   bin/tomorrow-skills build
   ```

2. Run every check: ShellCheck on every script, the drift between `src/` and the generated files, and every test.

   ```sh
   bin/tomorrow-skills check
   ```

   One test file runs on its own: `tests/test-<name>.sh`.

3. Commit as [Conventional Commits](https://www.conventionalcommits.org/), one change each, with a body that says
   why. Run `bin/tomorrow-skills setup` once: the hooks check the format for you. Versions and the changelog are
   computed from the subjects by release-please.

## What a pull request needs

- One change, made of small commits that each build.
- `bin/tomorrow-skills check` green. There is no CI on this repository: a green local `check` is the merge guard,
  so say in the pull request that you ran it.
- A test for a behavior change, a regression test for a bug fix.
- A skill or an agent that follows [the house style](docs/internal/skill-writing.md): principles with their reasons,
  steps that end on a checkable criterion, no shouting.
- The docs updated when behavior changes. A decision that outlives the pull request is an ADR in
  `docs/internal/adr/`.
