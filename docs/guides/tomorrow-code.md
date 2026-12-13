# Tomorrow Code

[Tomorrow Code](https://github.com/tomorrow-dev/tomorrow-code) (`tmrw`) reads the Tomorrow Skills plugins exactly
as Claude Code does, and goes further: the plugin tells it how work is done, what proves a change and what needs a
person, and `tmrw` enforces that while its agents work on their own. This guide covers installing, and what each
`tomorrow.*` field makes `tmrw` do.

## Install

If Claude Code already has the plugins, there is nothing to do: `tmrw` reads what Claude Code installed. Otherwise,
install them with `tmrw`:

```sh
tmrw plugin marketplace add tomorrow-dev/tomorrow-skills
tmrw plugin install tomorrow-skills@tomorrow-skills
tmrw plugin install tomorrow-security@tomorrow-skills   # and the other modules you need
```

Then, in each repository, ask the agent to run `tomorrow-skills setup` for the git hooks.

## What works as in Claude Code

The skills (with `/tomorrow-skills:<skill>` for the explicit ones), the agents, the `PreToolUse` guard and the
`tomorrow-skills` command on the agent's `PATH` all behave as the [Claude Code guide](claude-code.md) describes.
Claude Code ignores the `tomorrow.*` fields; `tmrw` reads them.

## The `tomorrow.*` fields

The core plugin declares, in the manifest of its Claude Code package:

```json
{
  "tomorrow": {
    "version": 1,
    "method": { "frame": "frame", "deliver": "execute", "verify": "verify", "review": "code-quality" },
    "proofs": ["tomorrow-skills check"],
    "boundary": { "sizes": ["L"], "commands": ["tomorrow-skills protected {base}"] }
  }
}
```

The source is [`src/tomorrow-skills/plugin.json`](../../src/tomorrow-skills/plugin.json); the build copies the block
into the Claude Code package only. The opencode and Codex packages have no use for it.

| Field | What `tmrw` does with it |
| --- | --- |
| `version` | `1`. A version `tmrw` does not know makes it ignore the whole block, with a warning, and keep its built-in method. |
| `method` | Replaces `tmrw`'s built-in method: its autonomous work frames with `frame`, delivers with `execute`, verifies with `verify` and reviews with `code-quality`. The mechanics stay `tmrw`'s: worktrees, proofs, the reviewer, budgets, the merge rules. |
| `proofs` | Run from the root of the worktree before `tmrw`'s daemon counts a change as delivered. A failing proof sends the work back to an agent with the command that failed. |
| `boundary.sizes` | A pull request of size `L` is merged only after a person approves it. |
| `boundary.commands` | A command that exits non-zero leaves the merge to a person. `tomorrow-skills protected {base}` does, when the change touches a [protected zone](../concepts/guards.md#protected-zones). |
| `{base}` | Replaced by the base commit of the change, its merge-base with the target branch, quoted for the shell. |

Which rules apply before a merge depends on `tmrw`'s guard profile: with `fast`, its default, the sizes; with
`safe`, the boundary commands as well. See [What still needs you](https://github.com/tomorrow-dev/tomorrow-code/blob/main/docs/guides/autonomous-work.md#what-still-needs-you)
in the Tomorrow Code documentation.

## Reviewers before delivery

Two agents carry a role in their frontmatter, which the build writes as `tomorrow.role`:

| Agent | Plugin | Role |
| --- | --- | --- |
| `reviewer` | `tomorrow-skills` | `reviewer` |
| `security` | `tomorrow-security` | `security` |

When a turn of the main conversation that did work ends, `tmrw` runs every agent with a role, the reviewers first,
in a fresh context on the diff since the base. Each report starts with `VERDICT: ok` or `VERDICT: block`. A
`block`, or a report that starts with no verdict, goes back to the session, which fixes what it says and ends its
turn again, up to three rounds in a row. Install `tomorrow-security` and every change gets a security review too.

## Next

- [Autonomous work](https://github.com/tomorrow-dev/tomorrow-code/blob/main/docs/guides/autonomous-work.md), in the
  Tomorrow Code documentation: projects, tickets, autonomy levels and parallel agents.
- [Guards](../concepts/guards.md): what blocks in every harness.
- [Agents reference](../reference/agents.md): the reviewer, security and browser agents.
