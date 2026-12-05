# Migrating from senior-mode

Tomorrow Skills was called senior-mode until 2.0.0. This page moves your harness and your repositories to the new
name, in about five minutes per machine plus a minute per repository.

Tomorrow Skills 2.0.0 is senior-mode 1.4.0 under a new name, plus a `migrate` command. The old names no longer
work: there is no `senior-mode` command and no plugin under the old name.

## 1. Remove the old plugins

In Claude Code:

```sh
claude plugin uninstall senior-mode@senior-mode   # and each senior-* module you installed
claude plugin marketplace remove senior-mode
```

For opencode or Codex CLI, delete the `senior-mode` links the old `install` created: skills, agents, commands,
plugins, and `~/.local/bin/senior-mode`.

## 2. Install Tomorrow Skills

Follow the guide of your harness: [Claude Code](guides/claude-code.md), [Tomorrow Code](guides/tomorrow-code.md),
[opencode](guides/opencode.md) or [Codex CLI](guides/codex.md). The modules have new names too:

| senior-mode | Tomorrow Skills |
| --- | --- |
| `senior-mode` | `tomorrow-skills` |
| `senior-security` | `tomorrow-security` |
| `senior-devops` | `tomorrow-devops` |
| `senior-legacy` | `tomorrow-legacy` |
| `senior-ui` | `tomorrow-ui` |
| `senior-org` | `tomorrow-org` |

## 3. Migrate each repository

In each repository set up under senior-mode:

```sh
tomorrow-skills migrate
```

It changes, and leaves uncommitted:

- `.senior-mode/` becomes `.tomorrow-skills/`, with `git mv` when it is tracked;
- the git hooks the old `setup` wrote are written again by the new one;
- the `senior-mode: allow-secret` markers become `tomorrow-skills: allow-secret` in the tracked files.

If `devops apply` had written `.github/workflows/senior-mode.yml`, `migrate` names it rather than changing it: run
`tomorrow-skills devops apply`, then delete the old workflow and the `senior-mode` ruleset. Review the changes and
commit them:

```sh
git commit -m "chore: migrate from senior-mode to Tomorrow Skills"
```

Until a repository is migrated, `check`, `ticket`, `devops`, `ratchet`, `org` and `protected` refuse to run there,
rather than silently ignore the settings in `.senior-mode/`. When both folders exist, `migrate` stops and asks you
to merge them by hand.

## senior-mode v1

senior-mode v1, the autonomous delivery daemon, stays at the tag `senior-mode--v0.9.0`. Autonomy now belongs to the
harness: [Tomorrow Code](https://github.com/tomorrow-dev/tomorrow-code) runs agents on their own and reads the
Tomorrow Skills plugins.

## Next

- [Getting started](getting-started.md): the first change with Tomorrow Skills.
- [Guards](concepts/guards.md): the hooks `migrate` rewrote.
- [FAQ](faq.md)
