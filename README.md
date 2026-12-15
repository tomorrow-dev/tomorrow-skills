<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/brand/skills-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/assets/brand/skills-light.svg">
    <img alt="Tomorrow Skills" src="docs/assets/brand/skills-light.svg" width="420">
  </picture>
</p>

<p align="center">
  <strong>Make your coding agent ship like a senior engineering team: framed, tested, reviewed, every time.</strong><br>
  Agent Skills for Claude Code, Tomorrow Code, opencode and Codex CLI · open source, MIT
</p>

<p align="center">
  <a href="https://github.com/tomorrow-dev/tomorrow-skills/releases"><img alt="Release" src="https://img.shields.io/github/v/release/tomorrow-dev/tomorrow-skills?sort=date&label=release&color=09090b"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-09090b"></a>
  <img alt="Harnesses: Claude Code, Tomorrow Code, opencode, Codex CLI" src="https://img.shields.io/badge/harnesses-Claude%20Code%20%C2%B7%20Tomorrow%20Code%20%C2%B7%20opencode%20%C2%B7%20Codex-09090b">
</p>

<p align="center">
  <a href="docs/getting-started.md">Get started</a> ·
  <a href="docs/reference/skills.md">Skills catalog</a> ·
  <a href="docs/README.md">Documentation</a> ·
  <a href="https://github.com/orgs/tomorrow-dev/discussions">Discussions</a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/media/frame-and-tdd-dark.gif">
    <img alt="In Tomorrow Code, /tomorrow-skills:frame sizes a request, asks the one open decision, writes the spec and slices tickets; then /tomorrow-skills:tdd delivers the first ticket red, then green" src="docs/assets/media/frame-and-tdd-light.gif" width="900">
  </picture>
</p>

---

## Why Tomorrow Skills

Coding agents are fast at the part that was never the bottleneck. Left alone, they start coding on a guess, call a
change done because it compiles, and commit a week of work in one go. Every skipped test and review is cheap for the
agent and expensive for you: the rework, the regression a customer finds, the pull request nobody can follow.

Tomorrow Skills gives your agent the habits of a seasoned team, and holds the few rules that cannot bend.

**Decide before coding.** The agent sizes each change by its risk, asks you only what you alone can answer, with a
recommended answer each time, and writes the decisions down: specs with testable acceptance criteria, ADRs for the
choices that are hard to reverse, tickets sliced so each one can ship on its own.

**Prove it, every time.** Test-first delivery, where every test is seen failing before it passes. No "done" until
the project's checks ran after the last edit and said so. No fix without a root cause.

**A history you can read.** Small Conventional Commits that each build and say why, so reviews, bisects and release
notes work.

**A second pair of eyes.** Reviews run in a fresh context that never saw the reasoning, against the spec and your
standards. A security review reads the change the way an attacker would.

**Rules that hold.** Git hooks and harness hooks refuse a committed secret, a commit subject that breaks the format,
a direct push to the default branch, and an agent's `--no-verify`. Your team's standards, applied by every agent, in
every session.

**Loads what the task needs.** Domain hubs (`work`, `testing`, `debug`, `code-quality`, `architecture`, `security`,
`frontend-ui`, `a11y-ux`, `backend-data`, `commit`, `verify`) load on their own when the task calls for them: a short
core, with references read only on demand. A hub ships auto only if its trigger evals prove it loads on the right
requests and stays out of the near-misses; heavy workflows (`frame`, `plan`, `finish`) wait for you to call them.

## Install

In Claude Code:

```sh
claude plugin marketplace add tomorrow-dev/tomorrow-skills
claude plugin install tomorrow-skills@tomorrow-skills
```

Then ask the agent, in each repository, to run `tomorrow-skills setup`: it installs the git hooks. Your first
framed change takes a few minutes: [Getting started](docs/getting-started.md).

## What you get

- **The core**, `tomorrow-skills`: skills for each step of the cycle (`frame`, `plan`, `execute`, `testing`,
  `debug`, `verify`, `finish`), for lasting decisions (`architecture`), for code health and review (`code-quality`), for every commit (`commit`) and
  to follow up (`docs`, and `work` for a status or a retro); a reviewer agent; the guards; `tomorrow-skills check` to prove a change, and `tomorrow-skills ticket`
  over `docs/backlog.md` or a GitHub Project.
- **Six modules**, each a plugin you add when a project needs it:

| Module | For |
| --- | --- |
| `tomorrow-security` | The `security` hub (auto): a diff review that keeps only proved findings, secret and static-analysis scans, the dependency audit, threat models, zones that need a person; the fresh-context security agent |
| `tomorrow-data` | The `backend-data` hub (auto): zero-downtime Postgres migrations linted by squawk, Row Level Security checked in the database, webhooks and payments, idempotency keys, the outbox, jobs and caches |
| `tomorrow-devops` | A CI that runs the checks, CODEOWNERS, release-please, a ruleset requiring a pull request |
| `tomorrow-legacy` | Taking over a codebase: hotspots, characterization tests, debt as tickets, metrics that only improve |
| `tomorrow-ui` | The `frontend-ui` hub (auto): a visual direction and tokens before code, generated-design tells caught by `slop-lint`, every state designed, screenshots at three widths in light and dark scored and judged in a fresh context; the `a11y-ux` hub (auto): WCAG 2.2 AA, keyboard patterns, forms and UX writing, a pinned axe and pa11y audit; a browser agent |
| `tomorrow-org` | One product across several repositories: shared tickets and checks, contracts, release order |

Every skill, agent and command is in the [generated catalog](docs/reference/skills.md), built from the sources so it
cannot drift from them.

## Harnesses

| Harness | Install | What it uses | Status |
| --- | --- | --- | --- |
| [Claude Code](docs/guides/claude-code.md) | Marketplace | Skills, agents, the guard hook, the CLI on the agent's `PATH` | Proven in real sessions |
| [Tomorrow Code](docs/guides/tomorrow-code.md) | Same marketplace | All of the above, plus the `tomorrow.*` fields: method, proofs, decision boundary, reviewers before delivery | Proven in a real session |
| [opencode](docs/guides/opencode.md) | `tomorrow-skills install opencode`, from a clone | Skills, a command per explicit skill, agents, a guard plugin | Proven in a real session |
| [Codex CLI](docs/guides/codex.md) | `tomorrow-skills install codex`, from a clone | Skills; the git hooks are the only guard | Generated, not yet proven |

## Documentation

- [Getting started](docs/getting-started.md): install, guard a repository, a first change from idea to review.
- [The rigor model](docs/concepts/the-rigor-model.md): every step of a change, and why it is there.
- [Guards](docs/concepts/guards.md): what blocks, and what is left to judgment.
- [Modules](docs/guides/modules.md): what each module adds, and when to install it.
- [All guides, concepts and the reference](docs/README.md).

Coming from senior-mode? Tomorrow Skills is its new name: [Migrating from senior-mode](docs/migrating-from-senior-mode.md).

## Tomorrow Code

Tomorrow Skills is the sister project of [Tomorrow Code](https://github.com/tomorrow-dev/tomorrow-code) (`tmrw`), a
coding agent you run on your own machine, compatible with Claude Code. Tomorrow Code runs the agents, on their own
when you want; Tomorrow Skills tells them how the work is done. Through its `tomorrow.*` fields, it declares which
command proves a change and what needs a person, and Tomorrow Code enforces both while its agents work.

## Contributing

Bug reports, ideas and pull requests are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md). Questions go to the
[tomorrow-dev discussions](https://github.com/orgs/tomorrow-dev/discussions), vulnerabilities through
[SECURITY.md](SECURITY.md).

## License

Tomorrow Skills is open source under the [MIT license](LICENSE). Changes are listed in [CHANGELOG.md](CHANGELOG.md).
