# Guards

Tomorrow Skills blocks only what cannot be negotiated: a secret in a commit, a commit subject that breaks the format,
and a direct push to the default branch. This page says how each guard works, where it runs, and what it does not
cover.

## What is non-negotiable

| Guard | Refuses | Held by |
| --- | --- | --- |
| Commit format | A subject that is not `<type>(<scope>)?: <what>`, with `!` allowed for a breaking change | `commit-msg` git hook |
| Secret scan | A commit that adds a credential | `pre-commit` git hook |
| Default branch | A push to the default branch | `pre-push` git hook, and the harness guard before the command runs |
| Hooks stay on | `--no-verify` on `git commit`, `push`, `merge` or `rebase`, and `-n` on `git commit` | The harness guard |

No flag lifts them. One setting does, for a project that chose it: a line `direct-push=allowed` in
`.tomorrow-skills/policy` (one `key=value` per line, `#` for comments) lets a push to the default branch through,
in the `pre-push` hook and in the harness guard alike. `--no-verify` stays refused. Everything else, framing, specs, tests, review, is judgment the skills explain and
leave to the model: nothing else blocks.

The commit types are `feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `ci`, `build`, `perf`, `style` and
`revert`. Subjects that git writes itself, starting with `Merge`, `Revert `, `fixup!`, `squash!` or `amend!`, pass.

## Git hooks

`tomorrow-skills setup` writes `commit-msg`, `pre-commit` and `pre-push` into the repository's hooks folder. Each is
a stub that calls `tomorrow-skills hook <name>`, so the rules live in one place and hold in every harness, and for
a person at a terminal too.

- **A hook that is not Tomorrow Skills'** is never replaced. `setup` prints `skip` and the command to call from
  your own hook, for example `tomorrow-skills hook pre-commit`.
- **The stub calls the CLI by the path it had during `setup`,** then falls back to `tomorrow-skills` on the
  `PATH`. Run `setup` again after you move or update Tomorrow Skills.
- **When the CLI cannot be found, the hook lets the operation through** and prints
  `tomorrow-skills not found: the <hook> guard did not run`. A missing tool does not lock you out of your
  repository, but the guard is off until you fix it.
- **The default branch** is the remote's `HEAD` branch (`origin/HEAD`), else `master` when only `master` exists,
  else `main`.

## Harness hooks

A git hook runs when the command already started. A harness with hooks can refuse the command before it runs, and
can stop an agent from turning the git hooks off:

| Harness | How | What it refuses |
| --- | --- | --- |
| Claude Code, Tomorrow Code | A `PreToolUse` hook on `Bash` in the core plugin runs `tomorrow-skills guard bash` | `--no-verify`, `-n` on a commit, a push to the default branch |
| opencode | The `tomorrow-skills` plugin runs the same guard on `tool.execute.before` of the `bash` tool | The same |
| Codex CLI | None | Only the git hooks hold |

`guard bash` exits 2 to block, as Claude Code expects, with the reason on stderr for the agent to read. It splits the
command on `&&`, `||`, `;` and `|`, and checks each `git` invocation. A push counts as a push to the default branch
when it names the default branch in a refspec, or when it names no refspec while the current branch is the default
one.

> [!NOTE]
> A person can still run `git push --no-verify`: the harness guard stops agents, not you. That is deliberate.

## The secret scan

The `pre-commit` hook reads the lines the commit adds, never the whole file, and matches them against
`bin/lib/secret-patterns`. It reports `file:line: kind`, never the value. It knows three kinds of pattern:

- **Tokens**, matched exactly: AWS access keys, GitHub, GitLab and npm tokens, Stripe keys and webhook secrets, Slack
  tokens and webhook URLs, Google API keys and OAuth client secrets, OpenAI and Anthropic keys, SendGrid keys, Azure storage keys, JSON Web Tokens
  and private key blocks.
- **Assignments** to a secret-looking name (`password`, `secret`, `token`, `api_key`, `credential`...), kept when the
  value has letters and digits and is not a placeholder (`example`, `changeme`, `your...`, `dummy`) or a dotted
  reference such as `config.api.key`.
- **Credentials in a URL**, kept unless the password is a template (`$X`, `{X}`, `<x>`, `%s`) or a placeholder.

When it fires, move the value to the environment or a secret store, and rotate it if it ever left your machine. A
real false positive takes the marker `tomorrow-skills: allow-secret` on its line, where a reviewer will see it.

## Protected zones

Some changes need a person whatever the checks say: authentication, payments, migrations, CI, infrastructure. List
them in `.tomorrow-skills/protected`, one glob per line, `#` for comments:

```text
# Changes here need a person
src/auth/*
migrations/*
.github/workflows/*
```

The globs are Bash patterns, in which `*` also matches `/`. `tomorrow-skills protected <base>` lists the files
changed since `<base>` that match one, and exits 1 when there is one; without a base, it looks at the staged and
unstaged changes.

Protected zones do not block a commit. They inform a decision: the `security` skill of
[`tomorrow-security`](../guides/modules.md#tomorrow-security) treats a hit as a merge a person must approve, and
[Tomorrow Code](../guides/tomorrow-code.md) runs the same command as a boundary before it merges on its own.

## Next

- [The rigor model](the-rigor-model.md): the judgment the skills hold, around these guards.
- [Modules](../guides/modules.md): `tomorrow-devops` puts the same rules on the server with a ruleset and a CI.
- [Command line](../reference/cli.md): `setup`, `hook`, `guard`, `protected`.
