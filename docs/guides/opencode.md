# opencode

Tomorrow Skills installs into opencode from a clone of its repository: skills, agents, a command per explicit
skill, and a plugin that runs the guard before the `bash` tool. This guide takes about two minutes.

## Install

1. Clone the repository somewhere it can stay. The install links to it, so it must not move.

   ```sh
   git clone https://github.com/tomorrow-dev/tomorrow-skills ~/.local/share/tomorrow-skills
   ```

2. Link it into opencode, for your user:

   ```sh
   ~/.local/share/tomorrow-skills/bin/tomorrow-skills install opencode
   ```

   Or for the current project only, into `./.opencode`:

   ```sh
   ~/.local/share/tomorrow-skills/bin/tomorrow-skills install opencode --project
   ```

3. Make sure `~/.local/bin` is on your `PATH`: the install links the `tomorrow-skills` command there (or into
   `$XDG_BIN_HOME`), because the skills call it and opencode does not put a plugin's commands on the `PATH`. The
   install says so when it is missing.

4. In each repository, run the setup for the git hooks:

   ```sh
   tomorrow-skills setup
   ```

The install links every package of `dist/opencode/`: the core and all five modules. Each entry is a symlink into
the clone; an existing entry that is not a symlink is left alone and reported as `skip`.

## What opencode gets

| Part | Where | What it is |
| --- | --- | --- |
| Skills | `skills/` | Every skill, for opencode's skill tool. |
| Commands | `command/` | One per explicit skill, named after it: `/frame`, `/execute`, `/security`. It loads the skill and passes your arguments. |
| Agents | `agent/` | `reviewer`, `security` and `browser`, as subagents. `reviewer` and `security` cannot edit. |
| Plugin | `plugins/tomorrow-skills.ts` | Runs `tomorrow-skills guard bash` before each `bash` call and refuses `--no-verify` and a push to the default branch. |

The folders are under `~/.config/opencode` (or `$XDG_CONFIG_HOME/opencode`), or `./.opencode` with `--project`.

## Call a skill

`commit`, `verify`, `testing`, `work` and `code-quality` are for the agent to use as it works. Start the others with their command:

```text
/frame let users export their data as CSV
/execute deliver the first ticket
/security
```

The [skills reference](../reference/skills.md) lists every skill.

## Update

```sh
git -C ~/.local/share/tomorrow-skills pull
```

The links follow the clone, so the skills update with it. Run `install opencode` again when a release adds a skill
or an agent, so it gets its link too, and `tomorrow-skills setup` in each repository when the clone moved.

## Remove

Delete the links the install created in opencode's folders (they point into the clone) and
`~/.local/bin/tomorrow-skills`, then the clone. In each repository, delete the git hooks whose second line is
`# tomorrow-skills hook, ...`.

## Next

- [Getting started](../getting-started.md): from step 2, a first change from framing to review.
- [Modules](modules.md): what each module adds.
- [Guards](../concepts/guards.md): what the plugin and the git hooks refuse.
