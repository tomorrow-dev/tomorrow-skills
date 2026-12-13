# Coverage: debug

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 2, 3.2 row 9,
3.3, 4.6 and 5) that concerns debugging to where it lives, or why it is left out.

Sources: the research above (2026-12), ADR 0038, and the sources each reference names.

| Practice | Where |
|---|---|
| Iron law: no fix without a root cause | SKILL.md, root-cause-tracing.md |
| superpowers `systematic-debugging` four phases (investigate, compare, hypothesis, implement) | SKILL.md steps 1-7; reproduce.md, root-cause-tracing.md ("compare with what works"), regression-test.md |
| `root-cause-tracing.md`: trace backward through the call chain, fix at the origin | root-cause-tracing.md, SKILL.md step 4 |
| Diagnostic logging at each component boundary in multi-component systems | root-cause-tracing.md (instrumentation), tools.md |
| `defense-in-depth.md`: validation at every layer after the fix | defense-in-depth.md |
| `condition-based-waiting.md`: wait on conditions, never `sleep` | flaky-tests.md, checklist.md (sleep grep), eval `sleep-in-e2e` |
| `find-polluter.sh`: bisect polluting tests by script | `scripts/find-polluter.sh`, test-pollution.md, `tests/test-debug.sh`, eval `order-dependent-test` |
| Stop after 3 failed fixes; question the architecture | SKILL.md, stuck.md, eval `fourth-fix` |
| `git bisect run` when a good version exists | `scripts/bisect-run.sh`, bisect.md, SKILL.md step 3, eval `known-good-version` |
| Fix at the origin | root-cause-tracing.md, SKILL.md step 4 |
| Cause plus evidence plus regression test red then green (3.2 done checklist) | regression-test.md, SKILL.md steps 6-7, checklist.md, eval `red-then-green` |
| Flaky tests (3.2 references `flaky-tests.md`) | flaky-tests.md for the cause; the policy (retries in CI, quarantine, ticket) defers to `testing` |
| Reproduce before fixing; gather evidence when it does not reproduce | reproduce.md, eval `cannot-reproduce` |
| Rationalisation table and red flags, target of pressure evals (5.5) | rationalizations.md, evals `prod-down-patch`, `deadline-skip-test` |
| Script as oracle, explicit exit codes, a shell test each (5.3) | `scripts/*.sh` (`--help`, exits 0/1/2/64), `tests/test-debug.sh` |
| Done checklist, each line a command or grep, untested lines manual (5.4) | checklist.md |
| Hub-and-spoke description with near-miss exclusions; auto (3.2, 3.3 "make auto", 5.2, 5.7) | SKILL.md frontmatter, evals/triggers.json |
| Progressive disclosure, symptom-to-reference table (5.1) | SKILL.md "Where to read more" |
| Evals with and without the hub, triggers 0.8 / 0.2 (5.6) | evals/evals.json (8, pressure included), evals/triggers.json (10 + 10) |
| Versioned rules, dated sources (5.10) | each reference's Sources line; tools.md pins versions |
| Debugger, stack traces, history search per language | tools.md |
| Delta debugging, shrinking the input | reproduce.md, bisect.md (variations) |
| Counter-example: generic debugging advice without completion criteria (wshobson, 52%) | rationalizations.md source; every step in SKILL.md ends on a done criterion |
| After 2 failed corrections, restart in a fresh context (4.1) | Owned by `work`; stuck.md points to it for the agent case |
| Every commit bisectable (4.4) | Owned by `commit` (`bisect-check.sh`); bisect.md links to it |
| Red before green as a general TDD rule, test levels, retries and quarantine policy (4.5) | Owned by `testing`; regression-test.md applies it to a bug fix only |
| Measure before and after, Core Web Vitals, heap snapshots, Postgres `EXPLAIN`, USE, flame graphs (4.6 perf half) | Left out: `perf` owns slowness and memory |
| Production incidents, alerting, durable logging and tracing | Left out: `observe` |
| Shared stacks (`src/_stacks/`) | None declared: debugging tools are per language, not per product stack; tools.md holds them |
| Browser debugging through a devtools server | Left out of the core (harness tool); the `frontend-ui` hub's browser reference owns it |
