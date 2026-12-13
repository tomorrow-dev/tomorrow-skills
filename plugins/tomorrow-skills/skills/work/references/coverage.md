# Coverage: work

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 2, 3.1, 3.2 row 1,
3.3, 4.1, 4.4 and 5) that concerns the agent's method to where it lives, or why it is left out.

Sources: the research above (2026-12), ADR 0038, the 2.0.0 restructuring (commit 05c7b256: one skill per step
of the cycle).

| Practice | Where |
|---|---|
| Read before editing; load the files you edit plus 1-2 references | SKILL.md §1, reading.md, context.md §1 |
| Search for an existing helper before writing one | reading.md §2 |
| Minimal scope: diff touches only own hunks | SKILL.md §2, anti-overengineering.md §2, checklist.md |
| Anti-overengineering list (no speculative abstraction, unrequested config, README, tests, impossible cases) | anti-overengineering.md §1, §3 |
| Extract at the third occurrence; structure separate from behaviour | anti-overengineering.md §1, §2 (commits: `commit`) |
| No plan for trivial work, never a one-step plan, update after each subtask | SKILL.md §3, planning.md |
| superpowers `brainstorming` / `writing-plans`: granularity only, planning opt-in | planning.md §1, §3; task writing stays in `plan` |
| Plan, execute, finish as explicit cycle steps (2.0.0) | Linked, not absorbed: the 2.0.0 restructuring (commit 05c7b256, one skill per step of the cycle) keeps them explicit; planning.md §2, SKILL.md §3 |
| Never revert changes you did not make; no `reset --hard` / `checkout --` without consent | SKILL.md §4, others-changes.md, `scripts/dirty-baseline.sh`, `tests/test-work.sh` |
| Worktrees for parallel work (superpowers `using-git-worktrees`) | others-changes.md §3, delegation.md §4 |
| Delegate only for 4 reasons; prompt with goal, scope, constraints, return format | SKILL.md §5, delegation.md §1, §2 |
| A subagent's success proves nothing until the diff is checked | delegation.md §3; the script lives in `verify` (`diff-after-agent.sh`) |
| Cheap model for mechanical work, strong for judgment | delegation.md §5 |
| After 2 failed corrections, restart in a fresh context with a rewritten prompt | SKILL.md §6, context.md §4 |
| Paste raw errors; isolate large output | context.md §2, §3 |
| Rulings log; stop only for irreversible, security-sensitive, shared side effect, broken plan | SKILL.md §7, autonomy.md §2, §4 |
| Batch questions with a recommended answer; under tickets, ask in the ticket | autonomy.md §3 |
| Proportionate gates (skill-writing.md) | autonomy.md §1, §2 |
| Instruction files: only what the code cannot say, no capitals, a check not an exhortation | SKILL.md §8, instruction-files.md |
| Org-wide definition of done (`studio-workflow`) | checklist.md; org-wide rules stay in `tomorrow-org` |
| Iron laws | SKILL.md |
| Fresh-context review | delegation.md §1 reason 3; the review itself is `code-quality` |
| Done checklist tied to commands | checklist.md |
| Rationalisation tables and red flags, pressure evals | anti-overengineering.md, delegation.md, autonomy.md, `evals/evals.json` |
| `retro`, `status` as references of `work` (research 3.3, ADR 0038 point 1) | retro.md, status.md; the explicit skills are removed |
| Evidence before claims, claim/evidence table | Left out: owned by `verify` (research 4.1 lists it under `verify`) |
| Conventional, bisectable commits | Left out: owned by `commit` |
| Root cause, bisect | Left out: owned by `debug`; the iron law is restated |
| Line-by-line check against the spec | Left out: owned by `verify` (acceptance criteria) |
| Harness Stop hook enforcing verify | Left out: harness wiring, see `verify` and harness/tmrw.md |
| Small PRs, size checked by script (research 4.4) | Left out: owned by `commit` and `code-quality` (`diff-size.sh`); anti-overengineering.md §2 keeps the diff to the request |
| Versions pinned with a date (research §5 item 10) | Not applicable: stack-independent, no tool versions cited |
| Stacks | None: the method is stack-independent |
