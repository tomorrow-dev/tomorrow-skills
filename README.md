<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/brand/skills-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/assets/brand/skills-light.svg">
    <img alt="Tomorrow Skills" src="docs/assets/brand/skills-light.svg" width="420">
  </picture>
</p>

<p align="center">
  The engineering discipline of a seasoned team, packaged as skills for AI coding agents.
</p>

<p align="center">
  <a href="https://github.com/tomorrow-dev/tomorrow-skills/releases"><img alt="Release" src="https://img.shields.io/github/v/release/tomorrow-dev/tomorrow-skills"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/github/license/tomorrow-dev/tomorrow-skills"></a>
  <img alt="Harnesses: Claude Code, opencode, Tomorrow Code" src="https://img.shields.io/badge/harnesses-Claude%20Code%20%C2%B7%20opencode%20%C2%B7%20Tomorrow%20Code-555">
</p>

Tomorrow Skills teaches your coding agent how a change should be framed, ticketed, specified, tested,
committed, verified, reviewed, secured and shipped. It works in any harness that reads Agent Skills and
uses each one to the full: Claude Code, opencode and [Tomorrow Code](https://github.com/tomorrow-dev/tomorrow-code).
A Codex CLI package is generated too, but not yet proven in a real session.

Tomorrow Skills does not run your agents: autonomy belongs to the harness
([ADR 0035](docs/internal/adr/0035-v2-rigor-core-and-modules.md), [vision](docs/internal/vision.md)).

## Install

Claude Code (Tomorrow Code reads the same plugins):

```sh
claude plugin marketplace add tomorrow-dev/tomorrow-skills
claude plugin install tomorrow-skills@tomorrow-skills
claude plugin install tomorrow-security@tomorrow-skills   # optional modules
claude plugin install tomorrow-devops@tomorrow-skills
claude plugin install tomorrow-legacy@tomorrow-skills
claude plugin install tomorrow-ui@tomorrow-skills
claude plugin install tomorrow-org@tomorrow-skills
```

opencode or Codex CLI, from a clone: `bin/tomorrow-skills install opencode` (or `codex`; add `--project`
to install into the current repository only). It also links the `tomorrow-skills` CLI into `~/.local/bin`.

Then, in each repository, `tomorrow-skills setup` installs the git hooks.

## What you get

- **Core** (`tomorrow-skills`): skills to frame (`frame`, `grill`, `spec`, `adr`, `triage`, `ready`,
  `to-tickets`), deliver (`tdd`, `commit`, `verify`, `review`, `debug`, `design`) and follow up
  (`status`, `docs`, `retro`); a reviewer that works in a fresh context; the guards (Conventional
  Commits, secret scan, no direct push to the default branch) in git and in the harness;
  `tomorrow-skills check` and `tomorrow-skills ticket` over `docs/backlog.md` or a GitHub Project.
- **`tomorrow-security`**: a security review from an attacker's point of view, `tomorrow-skills audit`
  (dependency auditors) and `tomorrow-skills protected` (zones that need a human).
- **`tomorrow-devops`**: `tomorrow-skills devops plan|apply [--local]` sets up a CI that runs
  `tomorrow-skills check`, CODEOWNERS, release-please and a ruleset requiring a pull request.
- **`tomorrow-legacy`**: take over an existing codebase with `tomorrow-skills hotspots`, characterization
  tests, debt as tickets, and `tomorrow-skills ratchet` for metrics that may only get better.
- **`tomorrow-ui`**: check an interface the way a user meets it: journeys as end-to-end tests,
  `tomorrow-skills shots` at three widths in light and dark, accessibility, and a browser agent.
- **`tomorrow-org`**: one product across several repositories: `.tomorrow-skills/product`,
  `tomorrow-skills org tickets|check` over all of them, cross-repository framing, contracts and release
  order.

Every skill waits to be called, except `commit` and `verify`. `tomorrow-skills help` lists the commands.

### On GitHub Free

Everything works on a free account. Two limits, which `tomorrow-skills devops` states when it meets them:

- A **private** repository has no ruleset or branch protection: the git hooks are then the guard against
  a direct push, and `devops apply` installs them.
- Actions on a private repository spends the account's minutes. Without Actions, `--local` keeps the
  guard in `tomorrow-skills check` before each merge, and no required status blocks the pull requests.

## Migrating from senior-mode

Tomorrow Skills 2.0.0 is senior-mode 1.4.0 under a new name ([ADR 0037](docs/internal/adr/0037-tomorrow-skills.md)),
plus a `migrate` command. The old names no longer work.

1. Remove the old plugins and marketplace:

   ```sh
   claude plugin uninstall senior-mode@senior-mode   # and each senior-* module you installed
   claude plugin marketplace remove senior-mode
   ```

   For opencode or Codex, delete the `senior-mode` links the old `install` created (skills, agents,
   commands, plugins, and `~/.local/bin/senior-mode`).
2. Install Tomorrow Skills as above.
3. In each repository, run `tomorrow-skills migrate`. It renames `.senior-mode/` to `.tomorrow-skills/`
   (with `git mv` when tracked), rewrites the git hooks the old `setup` installed, and renames the
   `senior-mode: allow-secret` markers. If `devops apply` had written `.github/workflows/senior-mode.yml`,
   run `tomorrow-skills devops apply`, then delete the old workflow and the `senior-mode` ruleset.
   Commit the result.

Until a repository is migrated, `check`, `ticket`, `devops`, `ratchet`, `org` and `protected` refuse to run
there rather than silently ignore its settings. senior-mode v1, the autonomous daemon, stays at the tag
`senior-mode--v0.9.0`.

## Tomorrow Code

Tomorrow Skills is the sister project of [Tomorrow Code](https://github.com/tomorrow-dev/tomorrow-code)
(`tmrw`), an agent harness compatible with Claude Code. `tmrw` runs the agents; Tomorrow Skills tells
them how the work is done, and declares through its `tomorrow.*` fields which command proves a change and
what needs a human.

## License

MIT. See [LICENSE](LICENSE). Changes: [CHANGELOG.md](CHANGELOG.md).
