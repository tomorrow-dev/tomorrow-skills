# Claude Code

Install Tomorrow Skills from its marketplace and Claude Code gets everything: the skills, the agents, the harness
guard, and the `tomorrow-skills` command on the agent's `PATH`. This guide covers installing, calling the skills,
updating and removing.

## Install

```sh
claude plugin marketplace add tomorrow-dev/tomorrow-skills
claude plugin install tomorrow-skills@tomorrow-skills
```

Add the [modules](modules.md) a project needs, each a plugin of the same marketplace:

```sh
claude plugin install tomorrow-security@tomorrow-skills
claude plugin install tomorrow-devops@tomorrow-skills
claude plugin install tomorrow-legacy@tomorrow-skills
claude plugin install tomorrow-ui@tomorrow-skills
claude plugin install tomorrow-org@tomorrow-skills
```

Then, in each repository, ask the agent to run `tomorrow-skills setup` to install the git hooks
([Guards](../concepts/guards.md)).

## What Claude Code gets

| Part | What it is |
| --- | --- |
| Skills | Every skill of the plugin. The explicit ones carry `disable-model-invocation: true`, so only you can start them. |
| Agents | `reviewer` (core), `security` (`tomorrow-security`), `browser` (`tomorrow-ui`), as subagents. `reviewer` and `security` get `Read, Grep, Glob, Bash` and no edit tool. |
| Hook | A `PreToolUse` hook on `Bash` that runs `tomorrow-skills guard bash` and refuses `--no-verify` and a push to the default branch. |
| CLI | The core plugin ships `bin/tomorrow-skills`; Claude Code puts a plugin's `bin/` on the `PATH` of the agent's shell. |

## Call a skill

`commit` and `verify` load on their own when the work calls for them. Every other skill waits for you: type its
name after the plugin's, with what it is about.

```text
/tomorrow-skills:frame let users export their data as CSV
/tomorrow-skills:debug the import job fails on files over 2 GB
/tomorrow-skills:review
/tomorrow-security:security
```

The [skills reference](../reference/skills.md) lists every skill with what it does.

> [!NOTE]
> An explicit skill cannot be started by the model, only by you. When `frame` asks the agent to size the change
> or write the spec, it follows the steps written in `frame`; to get the full guidance of `triage` or `spec`, call
> them yourself.

## The terminal outside Claude Code

The `tomorrow-skills` command is on the agent's `PATH`, not on yours. The git hooks do not need it there: they call
the CLI by its full path. To run the CLI from your own shell, use the copy in Claude Code's plugin folder, or clone the
repository and link it:

```sh
git clone https://github.com/tomorrow-dev/tomorrow-skills
ln -s "$PWD/tomorrow-skills/bin/tomorrow-skills" ~/.local/bin/tomorrow-skills
```

## Update

Refresh the marketplace and update the plugins from the `/plugin` menu in Claude Code. Then run
`tomorrow-skills setup` again in each repository: the git hooks point at the plugin folder of the version that wrote
them.

## Remove

Uninstall the plugins and the marketplace, then delete the hooks `setup` wrote in each repository
(`.git/hooks/commit-msg`, `pre-commit` and `pre-push`, when their second line is `# tomorrow-skills hook, ...`).

```sh
claude plugin uninstall tomorrow-skills@tomorrow-skills
claude plugin marketplace remove tomorrow-skills
```

## Next

- [Getting started](../getting-started.md): a first change, from framing to review.
- [Modules](modules.md): what each module adds, and when to install it.
- [Tomorrow Code](tomorrow-code.md): the same plugins, with agents that work on their own.
