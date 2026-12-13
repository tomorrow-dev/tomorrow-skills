# Modules

The core plugin, `tomorrow-skills`, holds the rigor every project needs. Six modules add what only some projects
need. This page says what each one adds and when it is worth installing.

| Module | Install it when | Adds |
| --- | --- | --- |
| [`tomorrow-security`](#tomorrow-security) | The code handles accounts, money, personal data, or outside input | The `security` skill and agent, `audit`, `protected` |
| [`tomorrow-data`](#tomorrow-data) | The project has a database, migrations, webhooks or payments | The `backend-data` skill |
| [`tomorrow-devops`](#tomorrow-devops) | The project has no CI, no protected default branch, or releases by hand | The `devops` skill, `devops plan\|apply` |
| [`tomorrow-legacy`](#tomorrow-legacy) | You inherit a codebase, or are about to change code nobody fully understands | The `legacy` skill, `hotspots`, `ratchet` |
| [`tomorrow-ui`](#tomorrow-ui) | The project has pages, components or styles | The `frontend-ui` hub, the `browser` agent, `shots` |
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

## tomorrow-data

A bad deploy rolls back in a minute; a locked table, a dropped column or a double charge does not. This module
holds the data side of a backend.

- **`backend-data`** loads by itself when a change touches a migration, a table or policy, a webhook, a payment, a
  retried endpoint, a queue or a cache. It writes migrations that run next to the code still deployed (expand and
  contract, `lock_timeout`, indexes `concurrently`, constraints `not valid` then validated), Row Level Security in
  the migration that creates each table, webhooks verified on the raw body and deduplicated on the event id,
  idempotency keys, and the transactional outbox.
- Its scripts are the proof: `scripts/lint-migrations.sh` runs squawk on the migrations and checks Supabase file
  names and edits to applied migrations; `scripts/check-rls.sh` lists, from a live database, the tables without
  RLS, the risky policies, the views that bypass it and the `security definer` functions without a fixed
  `search_path`. A missing squawk or psql is reported as unassessed, never as clean.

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

Unit tests prove the logic, not that a person can sign up on a phone in dark mode, nor that the page looks designed
rather than generated. This module builds and checks an interface the way users meet it.

- **The `frontend-ui` hub** loads by itself when a change touches `*.tsx`, `*.jsx`, `*.vue`, `*.svelte` or styles,
  or asks for a page or a component. It finds the project's design base, fixes a direction and a token plan before
  code, designs every state, and proves the result with screenshots it scores on a ten-criteria grid, then hands
  them to a judge in a fresh context. Its scripts: `slop-lint.sh` (generated-design tells, colours outside the
  tokens, `transition: all`, `h-screen`, magic z-index) and `ui-check.sh` (horizontal overflow and small targets in
  a real browser).
- **`a11y-ux`** loads on its own when a change touches a form, an interactive component or interface copy:
  WCAG 2.2 AA, the keyboard contract of each widget, accessible forms, UX writing and a Nielsen heuristic
  review. Its `scripts/audit-a11y.sh <url-or-html>...` runs pinned axe and pa11y (through `npx`, so Node.js
  22.13 or later) and fails on any Critical or Serious violation, or when a report is missing.
- **`tomorrow-skills shots <url> [--out <dir>] [--full-page]`** captures the page at 360, 768 and 1440 pixels wide,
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
