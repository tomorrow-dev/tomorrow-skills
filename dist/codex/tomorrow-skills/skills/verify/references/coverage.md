# Coverage: verify

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 3.1, 3.2 row 2,
3.3, 4.1, 4.4 and 5) that concerns verification to where it lives, or why it is left out.

Sources: the research above (2026-12) and ADR 0038.

| Practice | Where |
|---|---|
| Iron law: no "done" without evidence run in this session | SKILL.md, claims-evidence.md |
| Identify the command, run it in full, read output and exit code; each "done" cites a post-edit command | SKILL.md steps 1, 6; claims-evidence.md §1, §3, §4 |
| A subagent's report proves nothing until `git diff` / `git status` is checked | subagent-reports.md, `scripts/diff-after-agent.sh`, `tests/test-verify.sh` |
| "Requirements met" is a line-by-line check against the spec, not green tests | acceptance-criteria.md, SKILL.md step 3 |
| Acceptance criteria mapped to evidence (3.2 done checklist) | acceptance-criteria.md, checklist.md |
| No red-flag phrases before the check | SKILL.md red flags, rationalizations.md |
| Rationalisation tables and red flags, target of pressure evals (5.5) | rationalizations.md, evals.json (pressure cases) |
| `verify` reads the active hub's `checklist.md`; untested items marked manual (5.4) | checklists.md, SKILL.md step 4 |
| Pressure eval "it's obviously fine" (3.2) | evals.json `obviously-fine`, `deadline-push` |
| Behaviour exercised when checks cannot see it | SKILL.md, claims-evidence.md table |
| No fix without root cause (on failure) | SKILL.md step 2, defers to `debug` |
| Spec checklist and diff after subagent (3.3 decision) | checklists.md, subagent-reports.md |
| Harness Stop hook enforcing verify in unattended runs (5.7) | Left out of the core: a harness setting, not agent advice; Tomorrow Code specifics in harness/tmrw.md |
| After 2 failed corrections, restart in a fresh context | Left out: `execute` owns the agent's working loop; verify only proves the result |
| Delegation reasons and prompt shape; rulings log; stop conditions | Left out: `execute` owns delegation; verify only checks its result (`scripts/diff-after-agent.sh`) |
| Plan hygiene, scope | Left out: `plan` |
| Never revert others' changes, load only the files you will edit, instruction files, anti-overengineering | Deferred to the planned `work` hub (ADR 0038); nothing covers it today beyond `execute` |
| Paste raw errors, re-run after each change (aider, 4.1) | SKILL.md steps 1-2 (read the first error, run again), claims-evidence.md |
| Every commit bisectable (4.4) | Left out: `commit` hub (`bisect-check.sh`) |
| Fresh-context review (5.8) | Left out: `code-quality` |
| Evals with and without the hub, triggers 0.8 / 0.2 (5.6) | evals/evals.json, evals/triggers.json |
