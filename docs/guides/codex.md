# Codex CLI

Tomorrow Skills generates a package for Codex CLI and installs its skills from a clone. Read this first: the Codex
package is generated and covered by the build tests, but it has not been proven in a real Codex session yet. Claude
Code, opencode and Tomorrow Code have been. If you try it, a report of what worked and what did not is welcome in
the [issues](https://github.com/tomorrow-dev/tomorrow-skills/issues).

## Install

1. Clone the repository somewhere it can stay:

   ```sh
   git clone https://github.com/tomorrow-dev/tomorrow-skills ~/.local/share/tomorrow-skills
   ```

2. Link the skills into Codex, for your user (`~/.codex/skills`, or `$CODEX_HOME/skills`):

   ```sh
   ~/.local/share/tomorrow-skills/bin/tomorrow-skills install codex
   ```

   Or for the current project only, into `./.codex/skills`:

   ```sh
   ~/.local/share/tomorrow-skills/bin/tomorrow-skills install codex --project
   ```

3. Make sure `~/.local/bin` is on your `PATH`: the install links the `tomorrow-skills` command there, and the skills
   call it.

4. In each repository, install the git hooks:

   ```sh
   tomorrow-skills setup
   ```

The install links the skills of every package, the core and all five modules.

## What Codex gets, and what it does not

| Part | In Codex |
| --- | --- |
| Skills | Every skill. An explicit skill gets `agents/openai.yaml` with `allow_implicit_invocation: false`, so Codex does not load it on its own: ask for it by name. |
| Plugin manifest | Each package has a `.codex-plugin/plugin.json`; `install codex` links the skills only. |
| Agents | None. The `code-quality` and `security` skills fall back to `tomorrow-skills review`, which runs the agent in a new `codex exec --sandbox read-only` session. |
| Harness guard | None: Codex gets no hook from Tomorrow Skills. The git hooks are the only guard, so an agent that runs `git commit --no-verify` is not stopped before git. |

To run a review by hand:

```sh
tomorrow-skills review --harness codex
tomorrow-skills review main --harness codex --agent security
```

Without `--harness`, `review` uses the first of `claude`, `opencode` and `codex` it finds installed.

## Update and remove

`git pull` in the clone updates the linked skills. Run `install codex` again when a release adds a skill. To
remove, delete the links in the skills folder, `~/.local/bin/tomorrow-skills` and the clone, and the git hooks
`setup` wrote.

## Next

- [Getting started](../getting-started.md): from step 2, a first change from framing to review.
- [Guards](../concepts/guards.md): what the git hooks refuse.
- [Skills reference](../reference/skills.md): every skill and what it does.
