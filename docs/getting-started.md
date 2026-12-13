# Getting started

Install Tomorrow Skills in Claude Code, put its guards on a repository, and take a first change from an idea to a
reviewed commit. The install takes two minutes; the rest depends on how long you spend answering the agent's
questions.

Using another harness? Install with the [Tomorrow Code](guides/tomorrow-code.md), [opencode](guides/opencode.md)
or [Codex CLI](guides/codex.md) guide, then come back to step 2.

## What you need

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code), signed in.
- `bash` 4 or newer, `git` and `jq`. The guards read the harness's hook payload with `jq`: without it, the harness
  guard lets every command through (the git hooks still hold).
- A git repository with a way to prove a change: tests, a linter, a build. Step 3 shows how to declare it.
- Optional: `gh`, signed in, for the GitHub features (a GitHub Project as tracker, `tomorrow-skills devops`).

Tomorrow Skills is developed and tested on Linux.

## 1. Install the plugin

```sh
claude plugin marketplace add tomorrow-dev/tomorrow-skills
claude plugin install tomorrow-skills@tomorrow-skills
```

This installs the core: the skills, the `reviewer` agent, the harness guard, and the `tomorrow-skills` command,
which Claude Code puts on the agent's `PATH`. The [modules](guides/modules.md) (security, devops, legacy, UI,
organizations) are separate plugins you add when a project needs them.

## 2. Put the guards on your repository

Start Claude Code in your repository and ask it to run the setup:

```text
Run tomorrow-skills setup.
```

`setup` writes three git hooks, `commit-msg`, `pre-commit` and `pre-push`, each a stub that calls the
`tomorrow-skills` CLI:

```text
hook  .git/hooks/commit-msg
hook  .git/hooks/pre-commit
hook  .git/hooks/pre-push
```

From now on, in any harness and for you too, a commit needs a [Conventional Commits](https://www.conventionalcommits.org/)
subject, a commit that adds a secret is refused, and a push to the default branch is refused (unless `.tomorrow-skills/policy` says `direct-push=allowed`). A hook that was not
written by Tomorrow Skills is left alone, and `setup` tells you how to call the guard from it. See
[Guards](concepts/guards.md).

> [!IMPORTANT]
> The hooks call the CLI by the path it had when you ran `setup`. After you update the plugin, run
> `tomorrow-skills setup` again so they point at the new version.

## 3. Tell it how to prove a change

The `verify` skill runs the project's verification before the agent says "done" or commits: the one your harness
declares, else the command your `CLAUDE.md` or `AGENTS.md` names, else `tomorrow-skills check`, which runs, in order
of preference:

1. `.tomorrow-skills/check`, an executable you write, when it exists. It replaces detection.
2. Otherwise what it detects: the `lint`, `typecheck` and `test` scripts of `package.json` (with npm, pnpm, yarn
   or bun, from the lock file), `cargo fmt`, `clippy` and `test` for a `Cargo.toml`, `go vet` and `go test` for a
   `go.mod`, and `make check` when the `Makefile` has a `check` target.

Finding nothing is a failure, on purpose: nothing would prove the change. To declare your own:

```sh
mkdir -p .tomorrow-skills
printf '#!/bin/sh\nset -e\nnpm run lint\nnpm test\n' > .tomorrow-skills/check
chmod +x .tomorrow-skills/check
```

Then ask the agent to run `tomorrow-skills check`. It prints `ok` or `FAIL` per check, with the end of the output
of a failure, and exits 0 only when every check passes.

## 4. Frame a change

Pick something of a medium size, a feature you would give a teammate. Call the `frame` skill with the idea:

```text
/tomorrow-skills:frame add a --json flag to the export command
```

The agent sizes it S, M or L by its risk, reads the code, takes the reversible choices itself and says so in a
line, then asks you only what you alone can decide, in one batch, each with a recommended answer. It writes the
decisions down: a spec with acceptance criteria in `docs/specs/`, an ADR in `docs/adr/` for a choice that is hard
to reverse. A small change gets none of this: the agent says it is an S and delivers it.

Then `/tomorrow-skills:plan` slices it into tickets in `docs/backlog.md`, each a thin slice that can be delivered
on its own:

```sh
tomorrow-skills ticket list
```

## 5. Deliver it test-first

```text
/tomorrow-skills:execute deliver the first ticket
```

The agent takes the tickets one at a time, inline or in a fresh subagent each. For each acceptance criterion it writes a test, runs it and watches it fail, then writes the code that makes
it pass. Two skills load on their own: `verify` before it claims anything works, and `commit` to record the work as
small Conventional Commits whose body says why. The git hooks check every commit.

## 6. Review it in a fresh context

```text
/tomorrow-skills:code-quality review this branch
```

The `reviewer` agent reads the diff against the spec and your standards (`CLAUDE.md`, `AGENTS.md`,
`CONTRIBUTING.md`, the ADRs) without having seen how it was written, and returns its findings with evidence. The
agent checks the blocking ones against the code, then briefs you: what the change does, what blocks, and its
verdict. `/tomorrow-skills:finish` then verifies, pushes the branch and opens a pull request, and cleans up.

## Next

- [The rigor model](concepts/the-rigor-model.md): why each step exists, and what each size earns.
- [Modules](guides/modules.md): add a security review, a CI, legacy tooling, UI checks or several repositories.
- [Skills reference](reference/skills.md): every skill, what it does and how to call it.
