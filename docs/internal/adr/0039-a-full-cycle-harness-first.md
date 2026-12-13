---
id: 0039
title: one skill per step of the cycle, the harness first, gates in proportion
status: accepted
supersedes: 0035 point 12 in part (the blocked direct push becomes a project policy)
---

## Context

The core had sixteen skills, five of them for framing alone (`triage`, `frame`, `grill`, `spec`, `ready`,
plus `to-tickets`), and none for planning, executing a plan or closing a branch. `verify` and `commit`
required `tomorrow-skills check`, which fails on purpose when a project declares its verification another
way (a command in its instruction file, the harness's proofs). The pre-push guard refused a direct push
even for projects that deliver that way on purpose. Harnesses such as Tomorrow Code now plan, review cold,
run workflows and hold tickets themselves; the skills duplicated them.

## Decision (owner, 2026-12-12)

1. **One skill per step**, short, each naming the next: `frame` (size, facts, questions; absorbs `triage`,
   `grill`, `spec`), `plan` (absorbs `to-tickets`, `ready`), `execute` (inline or one fresh subagent per
   task), `tdd`, `debug`, `verify`, `review` (and receiving a review), `finish` (verify, deliver, clean up).
   `adr`, `design`, `commit`, `docs`, `status`, `retro` stay.
2. **Proportionate gates:** a human only for size L, product, production, data or security decisions and
   protected zones; otherwise recommendation plus a stated assumption. Questions come in one batch with a
   recommended answer.
3. **The harness first:** each process skill delegates to the capability the harness declares, and falls
   back to its portable steps. Under a ticket harness, questions go to the ticket and its sheet wins.
4. **Declared verification:** `verify` and `commit` accept the harness's verification, the command of the
   instruction file, `.tomorrow-skills/check`, then `tomorrow-skills check`. No check is said, not failed.
5. **Push policy:** `.tomorrow-skills/policy` with `direct-push=allowed` lets a push to the default branch
   through, in the `pre-push` hook and `guard bash`. `--no-verify` stays refused.
6. **No double rule:** a rule the harness enforces is pointed at, not restated.

## Alternatives considered

- **Keep the framing skills apart:** precise triggers. Rejected: five skills for one step cost tokens on
  every turn and fragment the method.
- **A config key per guard:** more control. Rejected: one file, one key, until a second need appears.

## Consequences

- `tomorrow.method.deliver` points at `execute`.
- `tomorrow-skills check` keeps failing when it finds nothing: it is the CLI's honest answer; the skills no
  longer depend on it alone.
