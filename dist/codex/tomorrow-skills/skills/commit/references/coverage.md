# Coverage: commit

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 3.1, 3.2 row 3,
3.3, 4.1, 4.4 and 5) that falls to this hub to the reference that holds it.

| Practice | Where |
|---|---|
| Conventional Commits 1.0.0: types, scope, `!`, footers | conventional.md; Tomorrow type list in harness/tmrw.md |
| commitlint green | conventional.md (checks), checklist.md |
| Every commit bisectable; `bisect-check.sh` with `git rebase -x` | bisectable.md, `scripts/bisect-check.sh`, `tests/test-commit.sh` |
| Structure and behaviour in separate commits (tidy first) | tidy-first.md, SKILL.md |
| Name the catalogue refactoring in the commit | tidy-first.md |
| Eval: a mixed refactor+feature diff must be split | evals/evals.json |
| Messages say why, not what | messages.md |
| Read the whole diff; leave out debug output and unintended generated files before staging | SKILL.md (step 2) |
| Tests in the same commit as their code | SKILL.md, bisectable.md |
| No secret committed (iron law), no `--no-verify` | SKILL.md; Tomorrow guard hook and marker in harness/tmrw.md |
| Never revert changes you did not make; no `reset --hard` without consent | history.md |
| Rationalisation tables and pressure evals | rationalisations.md, evals/evals.json |
| Done checklist tied to commands | checklist.md |
| Scripts as oracle, `--help`, exit codes, shell test | `scripts/bisect-check.sh` |
| Harness or project commit rules (trailers, one commit per item) win | SKILL.md, conventional.md |
| Provider and harness agnostic core | SKILL.md and references name only git and "the project's" hooks, types and check; Tomorrow specifics in harness/tmrw.md |
| Small PRs, size checked by script | Left out: the pull request is `finish` and `code-quality` (`diff-size.sh`) |
| Review comments labelled (Conventional Comments) | Left out: belongs to `code-quality` review |
| Characterization tests, legacy seams, hotspots, ratchet | Left out: belongs to `code-quality` and `testing` |
| Changelog and release notes from commits | Left out: belongs to `docs` (changelog.md) and `ci-cd` (releases.md) |
| Opening, merging and cleaning up the branch | Left out: `finish` owns it; this hub ends at the push |
| Bisect to find a regression | Left out: `debug` (bisect.md); this hub only keeps commits bisectable |
| Stack references (`stacks:`) | Left out: committing does not depend on a stack |
