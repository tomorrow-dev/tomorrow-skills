# Tomorrow Skills documentation

Everything you need to install Tomorrow Skills in your coding agent, put its guards on a repository, and take
changes from an idea to a reviewed, shipped pull request.

## Start here

- [Getting started](getting-started.md): install in Claude Code, then a first framed change, delivered test-first
  and reviewed.
- [Migrating from senior-mode](migrating-from-senior-mode.md): the rename, in three steps.

## Guides

| Guide | What you get |
| --- | --- |
| [Claude Code](guides/claude-code.md) | Install from the marketplace, call the skills, update and remove |
| [Tomorrow Code](guides/tomorrow-code.md) | The same plugins, plus the `tomorrow.*` fields: method, proofs, decision boundary, reviewers before delivery |
| [opencode](guides/opencode.md) | Install from a clone: skills, commands, agents and the guard plugin |
| [Codex CLI](guides/codex.md) | Install the generated skills, and what is not proven yet |
| [Modules](guides/modules.md) | Security, devops, legacy, UI and multi-repository products: what each adds, and when to install it |

## Concepts

- [The rigor model](concepts/the-rigor-model.md): frame, spec, tickets, test-first delivery, commit, verify,
  review, ship, and why each step is there.
- [Guards](concepts/guards.md): git hooks, harness hooks, the secret scan and protected zones.

## Reference

Generated from the sources by `tomorrow-skills build`, and checked for drift by `tomorrow-skills check`, so it
always matches the code.

- [Skills](reference/skills.md): every skill of every plugin.
- [Agents](reference/agents.md): the reviewer, security and browser agents.
- [Command line](reference/cli.md): every `tomorrow-skills` command.

## Help

- [FAQ](faq.md)
- Questions and ideas: [tomorrow-dev discussions](https://github.com/orgs/tomorrow-dev/discussions). Bugs:
  [issues](https://github.com/tomorrow-dev/tomorrow-skills/issues). Security issues: [SECURITY.md](../SECURITY.md).
- How the project was decided and built: the maintainers' [internal notes](internal/README.md).
