# Modules

The core plugin, `tomorrow-skills`, holds the rigor every project needs. Five modules add what only some projects
need. This page says what each one adds and when it is worth installing.

| Module | Install it when | Adds |
| --- | --- | --- |
| [`tomorrow-security`](#tomorrow-security) | The code handles accounts, money, personal data, or outside input | The `security` skill and agent, `audit`, `protected` |
| [`tomorrow-devops`](#tomorrow-devops) | The project has no CI, no protected default branch, or releases by hand | The `devops` skill, `devops plan\|apply` |
| [`tomorrow-legacy`](#tomorrow-legacy) | You inherit a codebase, or are about to change code nobody fully understands | The `legacy` skill, `hotspots`, `ratchet` |
| [`tomorrow-ui`](#tomorrow-ui) | The project has pages, components or styles | The `ui` skill, the `browser` agent, `shots` |
| [`tomorrow-org`](#tomorrow-org) | One product spans several repositories | The `org` skill, `org list\|tickets\|check` |

In Claude Code and Tomorrow Code, install a module as its own plugin:

```sh
claude plugin install tomorrow-security@tomorrow-skills
```

`tomorrow-skills install opencode` and `install codex` link every module at once. A module you do not use stays out of the
way: its skills wait to be called.

## tomorrow-security

A security bug is the one defect where mostly right is not good enough. This module looks at a change from outside,
with a reviewer who never saw the reasoning.

- **`/tomorrow-security:security`** checks a change in five steps: the protected zones it touches, the dependency
  audit, secrets the commit hook cannot see (logs, error messages, URLs, client bundles, fixtures), a review by the
  `security` agent in a fresh context, then a brief that says what blocks. Critical and high findings block the
  merge.
- **`tomorrow-skills audit`** runs the auditor of each ecosystem it finds, for high and critical vulnerabilities:
  `pnpm audit`, `yarn npm audit` or `npm audit` from the lock file, `cargo audit`, `govulncheck` and `pip-audit`. An
  ecosystem without its auditor installed fails: nothing would prove its dependencies clean.
- **`tomorrow-skills protected [<base>]`** lists the changed files inside the globs of `.tomorrow-skills/protected`
  ([Protected zones](../concepts/guards.md#protected-zones)).
- In Tomorrow Code, the `security` agent's role makes it review every change before delivery
  ([Tomorrow Code](tomorrow-code.md#reviewers-before-delivery)).

`audit` does not run inside `tomorrow-skills check` by itself. To make every check include it, call it from
`.tomorrow-skills/check`.

## tomorrow-devops

The guards on a laptop hold until someone works from another machine. This module puts the same rules on the server.

```sh
tomorrow-skills devops plan          # what apply would create, keep or update
tomorrow-skills devops apply         # do it
tomorrow-skills devops apply --local # no CI: the guard stays tomorrow-skills check before each merge
```

`apply` installs the git hooks, then writes, without committing:

- `.github/workflows/tomorrow-skills.yml`, a GitHub Actions workflow that runs `tomorrow-skills check` on every pull
  request and on pushes to the default branch. Add your toolchain's setup steps before the check.
- `.github/CODEOWNERS`, with your GitHub login, when no CODEOWNERS file exists.
- `release-please-config.json` and `.release-please-manifest.json`, when no release tool is set up. A project with
  changesets, semantic-release or goreleaser keeps it.

It then creates or updates a ruleset named `tomorrow-skills` on the default branch: a pull request for every change,
no force push, no deletion, and the `tomorrow-skills check` status required unless you chose `--local`. It requires
no approval, so a solo project is never stuck. It needs `gh`, a GitHub remote and admin rights. The
`/tomorrow-devops:devops` skill fits all of this to your stack, and reviews a setup that already exists.

> [!NOTE]
> On GitHub Free, a private repository has no rulesets: the API refuses them, and `devops` says so. The `pre-push`
> hook is then the only guard against a direct push. Actions on a private repository also spends the account's
> minutes; `--local` avoids it.

## tomorrow-legacy

Inherited code works, more or less, and people depend on what it does today, bugs included. This module helps you
understand it, pin it, then improve it in small steps.

- **`/tomorrow-legacy:legacy`** surveys the codebase (what runs, what fails, where it hurts), maps it for the next
  reader, writes characterization tests before any change, and registers the debt as tickets.
- **`tomorrow-skills hotspots [--since <date>] [-n <count>]`** lists the files changed most often in the last
  12 months, with their size: churn on a large file is where bugs concentrate.
- **`tomorrow-skills ratchet check|update`** freezes metrics so they only get better. List them in
  `.tomorrow-skills/ratchet`, one per line, a name and a command that prints a number, separated by a tab, with a
  third field `up` when higher is better:

  ```text
  lint-warnings	npx eslint . -f json | jq '[.[].warningCount] | add'
  coverage	npm run -s coverage:total	up
  ```

  `ratchet update` records the baseline in `.tomorrow-skills/ratchet-baseline`; commit both. From then on,
  `tomorrow-skills check` fails when a metric gets worse, and `ratchet update` locks each gain. It never records a
  worse value: lowering the bar is a hand edit a reviewer sees.

## tomorrow-ui

Unit tests prove the logic, not that a person can sign up on a phone in dark mode. This module checks an interface
the way users meet it.

- **`/tomorrow-ui:ui`** writes or updates one end-to-end test per journey the change touches, takes screenshots,
  runs a keyboard and accessibility pass, then asks the `browser` agent for a fresh look.
- **`tomorrow-skills shots <url> [--out <dir>] [--full-page]`** captures the page at 390, 768 and 1440 pixels wide,
  light and dark, into `shots/` by default. It uses the Playwright CLI through `npx`, so it needs Node.js; run
  `npx playwright install chromium` once if the browser is missing.
- **The `browser` agent** runs the journeys in a real browser, with the harness's browser tools when it has them
  (Chrome DevTools, Playwright MCP), and reports what a first-time user would trip on.

## tomorrow-org

A change that spans repositories fails in the seams: the API ships a field the app does not read yet, or the app
deploys before the API it needs. This module gives the product the same rigor across repositories.

List the repositories in `.tomorrow-skills/product`, in the repository where the product is framed, one per line,
a name and the path of its local clone separated by a tab:

```text
api	../api
app	../app
```

- **`tomorrow-skills org list`**: each repository, its current branch and its path.
- **`tomorrow-skills org tickets [todo|doing|done|open|all]`**: every repository's tickets, prefixed with its name.
- **`tomorrow-skills org check`**: every repository's checks, one after another. Run it before you merge a change
  to a shared contract.
- **`/tomorrow-org:org`** frames a change once for the product, writes the contracts between repositories first,
  and orders the tickets so every merge leaves the product working.

## Next

- [Skills reference](../reference/skills.md): every skill of every module.
- [Command line](../reference/cli.md): every command, with its files and formats.
- [Guards](../concepts/guards.md): the rules every module builds on.
