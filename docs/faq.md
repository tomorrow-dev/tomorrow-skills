# FAQ

Short answers to the questions people ask before and after installing Tomorrow Skills.

## Is Tomorrow Skills open source?

Yes. It is released under the [MIT license](../LICENSE): use it, change it, ship it in your own tools, commercially
or not.

## Does it run my agents?

No. Tomorrow Skills tells an agent how the work is done; the harness runs it. For agents that work on your tickets
on their own, with the same rules, use [Tomorrow Code](guides/tomorrow-code.md), which reads the Tomorrow Skills
plugins.

## Will it slow my agent down?

Only when you ask for it. Two short skills load on their own, `commit` and `verify`, because they protect every
change. Framing, specs, reviews and the rest wait for you to call them, so a one-line fix stays a one-line fix.

## Which harnesses does it support?

Claude Code, Tomorrow Code and opencode, each proven in a real session that delivered a ticket test-first, through the hooks, with
`tomorrow-skills check` green. A Codex CLI package is generated and tested
by the build, but not yet proven in a real session: see the [Codex guide](guides/codex.md).

## Do I need GitHub?

No. Tickets live in `docs/backlog.md` by default, the guards are git hooks, and `tomorrow-skills check` runs
locally. GitHub adds options: a GitHub Project as the tracker, and `tomorrow-devops` for a CI and a ruleset.

## Where do my tickets live?

In `docs/backlog.md` at the root of your repository: one checkbox line per ticket, `- [ ] M: the title`, with
`[~]` for doing and `[x]` for done; order is priority. To use a GitHub Project instead, write one line in
`.tomorrow-skills/tracker`:

```text
github-project <owner> <project number>
```

`tomorrow-skills ticket list|next|add|move` works the same on both.

## Can I turn a guard off?

No flag lifts the secret scan, the commit format or the default-branch rule. A real false positive in the secret
scan takes `tomorrow-skills: allow-secret` on its line. You can still run `git commit --no-verify` yourself; in a
harness with hooks, an agent cannot. See [Guards](concepts/guards.md).

## How do I add my own checks?

Write an executable `.tomorrow-skills/check`. When it exists, `tomorrow-skills check` runs it instead of detecting
your stack, and the agent treats its exit code as the proof.

## Why are some trigger phrases in French?

A skill's description lists the phrases that should start it. The maintainers work in English and French, so some
descriptions list both. The skills themselves are written in English.

## Does it work on macOS or Windows?

It is developed and tested on Linux. It needs `bash` 4 or newer (macOS ships 3.2), `git` and `jq`, and `migrate`
uses GNU `sed -i`. Windows has not been tried; WSL is the closest to what is tested.

## How do I report a bug or ask a question?

Bugs go to [issues](https://github.com/tomorrow-dev/tomorrow-skills/issues). Questions and ideas go to the
[tomorrow-dev discussions](https://github.com/orgs/tomorrow-dev/discussions). A vulnerability goes through
[SECURITY.md](../SECURITY.md), never a public issue.

## Next

- [Getting started](getting-started.md)
- [The rigor model](concepts/the-rigor-model.md)
- [Documentation index](README.md)
