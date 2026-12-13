# Coverage: code-quality

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 2, 3.1, 3.2 row 7, 3.3,
4.4 and 5) that falls to this hub to the reference that holds it, or says why it is left out.

Sources: the research above (2026-12), ADR 0038, and the absorbed `review` skill (removed in this batch).

| Practice | Where |
|---|---|
| Readability: names, functions, nesting, comments, consistency | readability.md |
| Refactor under green tests, in small steps | SKILL.md (refactoring), refactoring-catalog.md §1 |
| Name the catalogue refactoring in the commit | SKILL.md step 3, refactoring-catalog.md §1; commit message rules in `commit` |
| Refactoring catalogue (refactoring.com) | refactoring-catalog.md §2 |
| Large changes kept green: parallel change, branch by abstraction, strangler fig | refactoring-catalog.md §3, legacy-seams.md §6 |
| Smells and their cure | smells.md (Fowler's 24, plus dead code, impossible states, error swallowing) |
| Structure and behaviour separate (tidy first): when and which tidyings | tidy-first.md; splitting the commits: `commit` (tidy-first.md) |
| Legacy: change points, seams, characterization tests, then change (Feathers) | SKILL.md (legacy), legacy-seams.md §2-§4 |
| Sprout / wrap when the host is untestable | legacy-seams.md §5 |
| Characterization test before changing untested code (done checklist, eval) | checklist.md, evals.json `untested-legacy-change` |
| `tomorrow-legacy/legacy` absorbed as legacy-seams.md (research 3.3) | legacy-seams.md; the module itself stays as is for the takeover workflow (survey, debt tickets, ratchet), by decision of this batch |
| Review: approve when code health improves | SKILL.md (review), review.md §1 |
| Review in a fresh context; the reviewer agent stays (research 3.3, 5.8) | SKILL.md review step 3, review.md §2; `agents/reviewer.md` unchanged |
| Reviewer prompt in its own file (superpowers `requesting-code-review`) | `agents/reviewer.md`, review.md §2 |
| Receiving review: verify before implementing, no performative agreement | SKILL.md, review.md §9, rationalisations.md |
| Label each comment, blocking or not (Conventional Comments) | SKILL.md, review-comments.md |
| Google comment guidance: kind, why, direction, pushback | review-comments.md §2, §4 |
| Style settled by the linter, never blocked on by hand | SKILL.md (what blocks), review.md §1, §5, stack-ts.md and stack-rust.md (oracle tables) |
| Review speed, navigating a change | review.md §4, §8 |
| Small PRs, size checked by script | change-size.md, `scripts/diff-size.sh`, `tests/test-code-quality.sh` |
| Every commit bisectable | Left out: `commit` (`scripts/bisect-check.sh`); refactoring-catalog.md checks reuse it |
| Refactor hotspots (churn × size) | hotspots-ratchet.md §1-§3; reuses `tomorrow-skills hotspots` instead of a new `hotspots.sh` |
| Ratchet debt metrics | hotspots-ratchet.md §4 (`tomorrow-skills ratchet`) |
| Extract at the third occurrence | SKILL.md step 4, hotspots-ratchet.md §5, smells.md |
| Rust C-* checklist (C-CONV, C-GOOD-ERR, C-COMMON-TRAITS, C-SEND-SYNC, C-FEATURE...), `cargo clippy -- -D warnings` | stack-rust.md (`src/_stacks/rust.md`, section Code quality) |
| TypeScript stack (strict tsconfig, typescript-eslint, knip, TS smells) | stack-ts.md (`src/_stacks/ts.md`, section Code quality) |
| Heavy Rust builds on a named build host | Left out of the hub: a host name is one user's setup and belongs in their instruction file; stack-rust.md says to run heavy builds where the project says |
| Rationalisation tables, pressure evals | rationalisations.md, evals.json (`pressure-*`) |
| Done checklist tied to commands | checklist.md |
| Scripts as oracle with `--help`, exit codes and a shell test | `scripts/diff-size.sh`, `tests/test-code-quality.sh` |
| Provider and harness agnostic core | SKILL.md names commands and files only; Tomorrow Code specifics in harness/tmrw.md |
| Hub-and-spoke description with "Not for" exclusions | SKILL.md frontmatter, evals/triggers.json |
| UI evidence (screenshots) in a review of a screen | review.md §4 points to the frontend work's evidence; the method belongs to `frontend-ui` |
| Security review of a diff | Left out: `security` hub and its own fresh-context agent; review.md §4 asks for it |
| Finishing a branch (superpowers `finishing-a-development-branch`) | Left out: `finish` |
| Writing tests for new behaviour, TDD | Left out: `tdd` / `testing`; this hub only writes characterization tests |
| Performance refactoring | Left out: `perf` (measure first) |
| Module boundaries, API and data design | Left out: `design` / `architecture` |
