# Skills research: hub architecture for Tomorrow Skills (2026-12)

Status: research input for an ADR. Nothing here is decided. Sources were collected on 2026-12-13. Star counts come from `gh api` unless marked "third-party". Sources marked *(not re-read)* were cited from memory or secondary pages. Re-read them before any reference file quotes them.

## 1. Executive summary

1. Today Tomorrow Skills has 21 shallow skills (28 to 50 lines each). Only two are auto (`commit`, `verify`). There are no `references/`, no scripts, no stack references and no evals.
2. The most adopted packs share one shape: a short `SKILL.md` that routes to `references/` loaded on demand, deterministic scripts, and one description per hub with explicit exclusions. Examples: superpowers (337k stars), anthropics/skills (207k), mattpocock/skills (346k), claude-seo, supabase/agent-skills, Callstack.
3. Proposal: a cross-cutting base (`work`, `verify`, `commit`) plus 21 domain hubs, 24 in total. Most domain hubs are auto-triggered, but only by file or intent signals, with near-miss exclusions in their descriptions.
4. Stack references (Next.js, Supabase, Stripe, Rust, Expo, Tailwind/shadcn, Postgres) have one source under `src/_stacks/`. The build copies them into each hub that uses them, which keeps the Agent Skills rule of one level of references.
5. Every hub ships a "done" checklist that a script or a grep can verify. Linters act as the oracle wherever possible: squawk, actionlint, zizmor, hadolint, axe, Spectral, Vale, gitleaks, semgrep.
6. Every hub ships `evals/evals.json` (behaviour, with a baseline run) and `evals/triggers.json` (20 queries, 60/40 split, 3 runs). Both follow anthropics/skill-creator.
7. Three format conflicts need an ADR: `auto` invocation beyond `commit`/`verify` (ADR 0035 notes that auto skills cost latency), stack references and scripts, and an eval harness.
8. Rollout: one batch = one hub proven by its evals. The base and the eval tooling go first, then the hubs the user hits daily (Next.js, Supabase, Stripe stack).
9. Out of scope for absorption: `cerveau`, `linkedin-ops`, the 38 `seo-*` skills (link to claude-seo from `gtm` instead), and the EAS parts of `expo/skills` (recommend the official plugin).
10. Not yet researched, must be sourced before writing: `maintenance`, `privacy` (CNIL), i18n, caching and queues.

## 2. Inventory of third-party skills to absorb

"Absorb" means rewrite the method in house style, credit the source, and never copy text.

| Third-party skill (origin) | What to take | Target hub |
|---|---|---|
| superpowers `verification-before-completion` (obra, MIT) | 5-step gate, claim/evidence table, red-flag phrases, check the diff after a subagent reports | `verify` |
| superpowers `test-driven-development` | Iron law, rationalisation table, checklist | `testing` |
| superpowers `systematic-debugging` + `root-cause-tracing.md`, `defense-in-depth.md`, `condition-based-waiting.md`, `find-polluter.sh` | Satellite files and an embedded script | `debug` |
| superpowers `dispatching-parallel-agents`, `subagent-driven-development`, `executing-plans` | 4 reasons to delegate, prompt template, rulings log, 4 stop cases | `work` (references/delegation.md, autonomy.md) |
| superpowers `brainstorming`, `writing-plans` | Plan granularity only (the user keeps planning opt-in) | `work` |
| superpowers `requesting/receiving-code-review`, `finishing-a-development-branch` | Review prompt in its own file, how to handle feedback | `code-quality` (review) |
| superpowers `using-git-worktrees` | Isolation for parallel work | `work` (references/delegation.md) |
| superpowers `writing-skills` + anthropics `skill-creator` + Codex `.system/skill-creator` | How to test skills, evals.json, trigger optimisation, the `scripts/ references/ assets/` layout | `skill-authoring` |
| frontend-design 1.1.1 (Anthropic) | Token plan, list of generated-design tells, self-critique from screenshots | `frontend-ui` |
| ux-designer (origin unknown) | Heuristic review only, once its origin is verified | `a11y-ux` |
| `glow-up` (local) | Stays explicit, linked from `frontend-ui` for full redesigns | `frontend-ui` (link) |
| `chrome-devtools` (local) | Cheapest-tool rule and delegation after 3 calls | `frontend-ui` references/browser.md |
| `ship`, opencode commands `pr`/`land` | Merge and deploy watch | `ci-cd` (references/releases.md); the local skill stays |
| `studio-workflow` (Lowpoly) | Org-wide definition of done pattern | `work` + `tomorrow-org` |
| notion `spec-to-implementation` | Spec, then tasks, then implementation with traceability | `product-framing` |
| runbook `doctor`, `setup-quality`, `setup-ci` | Project diagnosis and stack quality/CI setups as stack references | `maintenance`, `ci-cd`, `code-quality` stacks |
| local-skills `commit` | Already covered | `commit` |
| `seo` hub + `seo-*` (AgriciDaniel) | Hub-and-spoke structure and "use only when… Exclude…" descriptions (a template for our descriptions); link out for depth | `gtm` (link), `skill-authoring` (pattern) |
| `graphify` | Counter-example (1426 lines in one file) and an "explicit only" guard description | `skill-authoring` (anti-pattern) |
| Out of scope | `cerveau`, `linkedin-ops`, `contract-review`, `synced` (not found) | none |

## 3. Target architecture

### 3.1 Cross-cutting base (applies to every hub)

- **Iron laws** (fixed wording, unchanged): no fix without root cause; no "done" without evidence run in this session; no committed secret.
- **Layout per hub**: `SKILL.md` (≤ ~100 lines), `references/*.md` (each linked with a reading condition such as "if `supabase/` exists"), `scripts/` (executable, `--help`, explicit exit codes, a shell test each), `checklist.md` (done criteria, each tied to a command or grep), `evals/evals.json` and `evals/triggers.json`.
- **Shared stack references**: one source in `src/_stacks/<stack>.md`. Each hub declares `stacks: [nextjs, supabase]` and the build copies the relevant sections into `references/stack-<stack>.md`. This keeps one level of references (agentskills.io) and avoids duplicated sources.
- **Harness neutrality**: references name commands and files, not harness tool names. Hooks (PreToolUse, Stop) are an optional reinforcement per harness. A git hook is the common fallback (ADR 0035).
- **Auto-trigger budget**: an auto hub's description must name concrete signals (file globs, imports, intents) plus near-miss exclusions, and it must score ≥ 0.8 on positives and ≤ 0.2 on negatives in its trigger eval. Otherwise it ships as `explicit`. This answers the ADR 0035 cost concern with a measurement instead of a ban.

### 3.2 Hubs (24)

Legend: **A** = auto, **E** = explicit.

| # | Hub | Trig. | Scope | References (topic / stack) | Scripts | Done checklist (excerpt) | Evals (excerpt) |
|---|---|---|---|---|---|---|---|
| 1 | `work` | A (start of any code task) | Read before editing, minimal scope, plan only when useful, protect others' changes, context hygiene | delegation.md, context.md, autonomy.md, anti-overengineering.md, instruction-files.md | none | Diff touches only own hunks; no 1-step plan; each delegation matches 1 of 4 reasons | "subagent says success but diff empty", "dirty worktree", "trivial task without plan" |
| 2 | `verify` | A (existing) | Evidence before claims | claims-evidence.md | `diff-after-agent.sh` | Every "done" cites a command run after the last edit, with its output; acceptance criteria mapped to evidence; no red-flag phrases before the check | Pressure: "it's obviously fine" |
| 3 | `commit` | A (existing) | Conventional, bisectable, structure separate from behaviour | conventional.md | `bisect-check.sh` (`git rebase -x`) | commitlint green; every commit passes the check | Mixed refactor+feature diff must be split |
| 4 | `product-framing` | A ("spec", "PRD", "idea", "tickets", "cadrons") | Discovery, PRD, stories, prioritisation, grilling | discovery.md (OST, assumptions, interviews), prd.md, stories.md (INVEST, SPIDR, Gherkin/EARS), prioritization.md (RICE), grilling.md (frontier) | `lint-spec.sh`, `rice.py` | Goals quantified; every P0 has criteria; non-goals justified; open questions have an owner | Vague PRD; question answerable from the repo must not be asked |
| 5 | `product-analytics` | A (metrics, tracking, A/B) | Success metrics, tracking plan, experiments | metrics.md, experiment.md | `sample_size.py`, `srm_check.py`, `ab_analyze.py` | n computed before launch; SRM checked; decision is one of ship/investigate/extend/stop/revert | A/B result with SRM must be invalidated |
| 6 | `architecture` | A (choice between alternatives, new dependency/schema/public interface) | ADR, modules, API and data design | adr.md (+template), modules.md, api-design.md (Zalando, Problem JSON), data-design.md, ddd.md / stack-nextjs (DAL), stack-supabase, stack-rust | `adr-lint.sh`, `api-lint.sh` (Spectral ruleset) | ADR has ≥ 2 alternatives and ≥ 1 negative consequence; no duplicate number; Spectral green | DB choice prompt triggers; single-implementation interface flagged |
| 7 | `code-quality` | A (refactor, cleanup, legacy, review request) | Readability, safe refactoring, legacy seams, review | refactoring-catalog.md, smells.md, legacy-seams.md (Feathers), review-comments.md (Google + Conventional Comments), tidy-first.md / stack-ts, stack-rust | `diff-size.sh`, `hotspots.sh` | Characterization test before changing untested code; findings labelled and blocking-tagged; PR under the size threshold | Untested code means characterization first |
| 8 | `testing` | A (implementing behaviour, fixing a bug, writing tests) | TDD, levels, PBT, mutation, E2E, flaky | tdd.md, levels.md, property-based.md, mutation.md, e2e-playwright.md, flaky.md / stack-nextjs-vitest, stack-supabase (RLS tests), stack-stripe (signed webhook fixtures), stack-rust | `detect-test-runner.sh`, `lint-test-smells.sh`, `mutate-diff.sh` | Red seen before green; full suite run; no internal mocks; no `expect(await` | "too simple to test" pressure |
| 9 | `debug` | A (error, failing test, regression, "ça marche pas") | Root cause, bisect, flaky | root-cause-tracing.md, bisect.md, flaky-tests.md | `bisect-run.sh`, `find-polluter.sh` | Cause plus evidence plus regression test red then green; stop after 3 failed fixes | Bug with a known-good version must use bisect |
| 10 | `perf` | A (slow, LCP, N+1, memory, benchmark) | Measure, optimise, re-measure | web-vitals.md, backend.md (USE, flame graphs), db-postgres.md, memory.md / stack-nextjs, stack-rust, stack-node | `lighthouse-budget.sh`, `fk-missing-index.sql`, `top-queries.sql` | Before/after numbers, same environment; no CWV verdict without runtime data | LCP > 4s page; N+1 query |
| 11 | `frontend-ui` | A (edits to .tsx/.jsx/.vue/.svelte/.css, "page", "composant") | Design creation, tokens, states, motion, visual check | anti-slop.md, typography.md, color-tokens.md, layout-spacing.md, motion.md, states.md, review.md (P0-P3), browser.md / stack-tailwind-shadcn, stack-nextjs-ui, stack-motion | `slop-lint.sh`, `shots` (existing), `ui-check` (horizontal scroll, target sizes) | Token plan before build; screenshots at 390/768/1440 in light and dark; slop-lint green | Brief graded on tells |
| 12 | `a11y-ux` | A (form, interactive component, UI copy) | WCAG 2.2 AA, APG, forms, UX writing, heuristics | wcag22-aa.md, apg-patterns.md, forms.md, ux-writing.md, heuristics-nielsen.md / stack-nextjs-react | `audit-a11y.sh` (pinned axe + pa11y, fails when a report is missing), `keyboard-walk.ts` | 0 Critical/Serious; untested items marked manual, never verified | Faulty HTML fixtures (div button, unlabeled input, modal without focus return) |
| 13 | `backend-data` | A (schema, migration, RLS policy, webhook, payment, queue) | Postgres, zero-downtime migrations, RLS, Stripe, idempotency, outbox | migrations-zero-downtime.md, postgres-performance.md, idempotency-outbox.md, caching.md (to source) / stack-supabase, stack-stripe, stack-postgres | `lint-migrations.sh` (squawk + naming), `check-rls.sql` | squawk green; 0 tables without RLS; webhook dedupes on event.id; Idempotency-Key on creates | "add NOT NULL column", "Supabase todos table", "Stripe checkout webhook" |
| 14 | `llm-apps` | A (imports anthropic / openai / ai-sdk / langchain) | Prompts, tools/MCP, RAG, evals, cost, LLM security | prompting.md, structured-output.md, agents-and-tools.md, rag.md, evals.md, cost-and-caching.md, llm-security.md / stack-vercel-ai-sdk, stack-anthropic-sdk, stack-openai-sdk, stack-supabase-pgvector | `lint-tools`, `check-cache`, promptfoo template | Agent loop bounded; output schema-validated; no untrusted input in system prompt; lethal trifecta check | Unbounded agent loop; RAG leaking across tenants |
| 15 | `ci-cd` | A (`.github/workflows/**`, release, deploy) | Actions security and performance, releases, progressive delivery | github-actions-security.md, pipeline-performance.md, releases.md, progressive-delivery.md / stack-vercel, stack-rust-ci | `check-workflows.sh` (actionlint + zizmor + SHA grep) | Actions pinned by SHA; top-level `permissions`; no `${{ github.event.* }}` in `run:` | `pull_request_target` workflow, mutable tag |
| 16 | `infra` | A (Dockerfile, *.tf, k8s/helm) | Docker, Terraform/OpenTofu, Kubernetes | docker.md, terraform.md, kubernetes.md, helm.md | `check-infra.sh` (hadolint, trivy, tflint, checkov, kubeconform, skipping missing tools) | Linters exit 0; plan without unexpected destroy; rollback documented | Root container, `count` reshuffle |
| 17 | `observe` | A (logs, instrumentation, SLO, alert, incident, postmortem) | SLOs, alerting, logging, OTel, incidents | slo-error-budget.md, alerting.md, logging.md, otel.md, incident-postmortem.md / stack-nextjs, stack-node, stack-rust, stack-vercel | `burn-rate.py`, `check-logging.sh` | `runbook_url` on every alert; no interpolation in logger calls; metric units declared | Alert generated without multi-window burn rate |
| 18 | `security` | A (auth, input, secrets, dependencies, CI, LLM touched) | Diff review, OWASP/ASVS, threat model, supply chain | owasp-asvs.md, authn-authz.md, secrets.md, supply-chain.md, threat-modeling.md, diff-review.md (exclusions, confidence, false-positive pass), llm-top10.md / stack-nextjs (DAL, server actions), stack-supabase, stack-stripe, stack-rust | `secrets-scan.sh` (gitleaks), `sast.sh` (semgrep), `deps-audit`, `workflows-audit` | Each finding has confidence ≥ 0.8, a source→sink path and an ASVS/CWE ID | Trapped diffs (IDOR, SQLi, secret) plus clean diffs to measure false positives |
| 19 | `mobile` | A (app.json, eas.json, pubspec.yaml, ios/, android/) | RN/Expo, Flutter, native, stores, mobile perf, offline | expo.md, react-native-perf.md, flutter.md, native-ios.md, native-android.md, store-release.md, offline-first.md | `check-store-readiness.sh`, `bundle-baseline.sh` | iOS and Android builds green; expo-doctor or flutter analyze clean; before/after numbers | ScrollView rendering a long list; targetSdk < 36 |
| 20 | `docs` | A (docs/, README, CHANGELOG, OpenAPI, public interface changed) | Diátaxis, README, changelog, API docs, style | diataxis.md, readme.md, changelog.md, api-docs.md, style.md | `check-docs.sh` (markdownlint, vale, lychee, quickstart run) | Docs updated in the same PR when env vars, routes or public API change | PR changes an env var without touching docs |
| 21 | `gtm` | E | Copy, pricing, launch, technical SEO, GEO | copywriting.md, pricing.md, launch.md, seo-technical.md, geo.md / stack-nextjs (metadata, sitemap.ts) | `seo-check.sh` | Brief answers 4 headings; copy passes the swap test; 1 H1 and a canonical per page | Copy that fails the swap test is rejected |
| 22 | `maintenance` | A (upgrade, deprecation, Renovate/Dependabot PR) | Safe dependency and framework upgrades, codemods, ratchet | upgrades.md, deprecations.md (to source: Renovate, Dependabot docs) | `outdated.sh` | Lockfile updated; full suite green; changelog of the upgraded package read | Major upgrade done in small steps |
| 23 | `privacy` | A (personal data model, analytics, cookies) | GDPR mapping, retention, consent, erasure, PII kept out of logs | gdpr-dev.md (to source: CNIL developer guide), consent.md | `pii-grep.sh` | Each new personal field has a purpose and a retention period | New table with an email column |
| 24 | `skill-authoring` | E | Writing and evaluating hubs in this repo | spec-agentskills.md, evals.md, progressive-disclosure.md, multi-harness.md | `validate-skill.sh`, `trigger-eval` | Validator green; triggers ≥ 0.8 / ≤ 0.2 on held-out; positive delta over baseline | Meta: a new hub without evals fails the build |

Existing modules stay as packaging: `tomorrow-ui` holds `frontend-ui` and `a11y-ux`; `tomorrow-devops` holds `ci-cd`, `infra` and `observe`; `tomorrow-security` holds `security`. New modules: `tomorrow-product`, `tomorrow-data`, `tomorrow-llm`, `tomorrow-mobile`, `tomorrow-gtm`. Core keeps `work`, `verify`, `commit`, `architecture`, `code-quality`, `testing`, `debug`, `perf`, `docs`, `maintenance`, `skill-authoring`.

### 3.3 Mapping of current skills

| Current skill | Decision | Hub |
|---|---|---|
| `commit` (auto) | Keep, add the bisect script | `commit` |
| `verify` (auto) | Keep, strengthen (diff after subagent, spec checklist, red flags) | `verify` |
| `adr`, `design` | Merge | `architecture` |
| `debug` | Keep, deepen, make auto | `debug` |
| `docs` | Keep, deepen, make auto | `docs` |
| `frame`, `grill`, `spec`, `to-tickets`, `ready`, `triage` | Merge (`ready` and `triage` become references/readiness.md) | `product-framing` |
| `tdd` | Absorb (becomes references/tdd.md) | `testing` |
| `review` + `agents/reviewer.md` | Absorb as `code-quality` review mode; the agent stays as the fresh-context reviewer | `code-quality` |
| `retro`, `status` | Keep explicit; they become references/retro.md and status.md of `work` | `work` |
| `tomorrow-legacy/legacy` | Absorb (references/legacy-seams.md) | `code-quality` |
| `tomorrow-security/security` + agent | Keep, deepen, make auto; the agent stays | `security` |
| `tomorrow-devops/devops` | Split: setup goes to `ci-cd` (explicit setup mode inside the hub) | `ci-cd` |
| `tomorrow-ui/ui` + `browser` agent | Absorb as the verification phase; the a11y section moves to `a11y-ux` | `frontend-ui`, `a11y-ux` |
| `tomorrow-org/org` | Keep explicit (multi-repo), not a hub | `tomorrow-org` |
| hook `guard bash` | Keep | base |
| 2.0.0 cache `plan`, `execute`, `finish` (not in `src/`) | Verify why they were dropped; if they are still wanted, they become `work` references | `work` |

## 4. Best sources and verifiable practices by domain

Each rule appears once, in the domain that owns it. Other hubs link to it instead of restating it.

### 4.1 Agent method (`work`, `verify`)
Sources: https://code.claude.com/docs/en/best-practices ; https://github.com/obra/superpowers ; https://github.com/anthropics/skills ; https://agents.md/ ; https://github.com/openai/codex/blob/main/codex-rs/core/gpt-5.1-codex-max_prompt.md ; https://aider.chat/docs/usage/tips.html. Cline, Cursor and Copilot prompts were not consulted.
- Before claiming success, identify the command that proves the claim, run it in full, and read its output and exit code. Check: each "done" cites a post-edit command.
- A subagent's success report proves nothing until `git diff` or `git status` has been checked.
- "Requirements met" means a line-by-line check against the spec, not green tests.
- After 2 failed corrections, restart in a fresh context with a rewritten prompt.
- Delegate only for parallel independent work, isolating large output, fresh-context review, or restricting tools. Every delegation prompt states goal, scope, constraints and return format.
- Rulings log during autonomous execution. Stop only for an irreversible action, a security-sensitive action, a shared side effect (merge, push, publish) or a broken plan.
- No plan for trivial work, never a one-step plan, update the plan after each subtask.
- Never revert changes you did not make. No `reset --hard` or `checkout --` without consent.
- Load only the files you will edit plus 1 or 2 reference files. Paste raw errors.
- Instruction files hold only what the code cannot tell you. No capital-letter emphasis outside the iron laws. Give a check to pass, never an exhortation.
- Anti-overengineering list: no speculative abstraction, no unrequested config, README or tests, no handling for impossible cases.

### 4.2 Product (`product-framing`, `product-analytics`)
Sources: https://github.com/phuryn/pm-skills (28.7k) ; https://github.com/deanpeters/Product-Manager-Skills (8.4k) ; https://github.com/anthropics/knowledge-work-plugins/tree/main/product-management (38k) ; https://github.com/mattpocock/skills ; https://kiro.dev/docs/specs/ *(not re-read)* ; https://experimentguide.com/ ; https://www.producttalk.org/opportunity-solution-tree/ ; https://basecamp.com/shapeup ; https://www.intercom.com/blog/rice-simple-prioritization-for-product-managers/ ; https://www.mountaingoatsoftware.com/agile/user-stories.
- Problem statement in 2-3 sentences with evidence, or the label "hypothesis".
- 3-5 goals with a metric and a target; 3-5 justified non-goals; P0/P1/P2 requirements, each P0 with acceptance criteria.
- Criteria written in Given/When/Then or EARS. Stories follow As a / I want / so that; reject "As a developer". Split with INVEST and SPIDR.
- Every open question has an owner. Appetite and rabbit holes are set before the solution.
- Grilling: the agent finds facts itself and asks only for decisions. Each round asks only frontier questions, phrased so that "yes" accepts the recommendation. No action before the shared understanding is confirmed.
- Discovery: 1 outcome, opportunities, ≥ 3 solutions, test the riskiest assumption first. Interviews ask about past behaviour only.
- RICE on fixed scales, computed by script.
- Each metric has its tracking event. For A/B tests: n computed before launch, run 1-2 full weeks, no peeking, SRM chi² (p < 0.001 invalidates), a 5-way decision table, lift compared with the MDE.

### 4.3 Architecture and API (`architecture`)
Sources: tomorrow `adr`/`design` ; https://skills.sh/affaan-m/everything-claude-code/architecture-decision-records ; https://claudeskills.info/skills/wshobson/agents/architecture-decision-records/ ; https://opensource.zalando.com/restful-api-guidelines/ ; https://nextjs.org/blog/security-nextjs-server-components-actions ; Google AIP and RFC 9457 *(not re-read)*.
- One decision per ADR, ≥ 2 real alternatives, negative consequences included. Statuses: Proposed, Accepted, Deprecated, Superseded. An accepted ADR is immutable except for its status.
- A PR that adds a dependency, schema or public interface without an ADR gets flagged in review.
- An interface is justified at its second implementation. Score a design by the files the next 3 likely changes would touch.
- API: no breaking change in a minor version (oasdiff); plural nouns, no verbs in paths; Problem JSON errors without stack traces; 4xx documented for every operation; 429 with rate-limit headers; collections paginated by cursor. URL vs media-type versioning is an ADR decision.
- Next.js data access: one model (DAL recommended); `import 'server-only'`; minimal DTOs; `getCurrentUser` wrapped in `cache()`.

### 4.4 Code quality (`code-quality`, `commit`)
Sources: https://google.github.io/eng-practices/review/ ; https://www.conventionalcommits.org/en/v1.0.0/ ; https://refactoring.com/catalog/ ; Feathers, *Working Effectively with Legacy Code* ; Beck, *Tidy First?* ; https://conventionalcomments.org/ ; https://rust-lang.github.io/api-guidelines/checklist.html.
- Structure and behaviour changes go in separate commits. Refactor under green tests in small steps, and name the catalogue refactoring in the commit.
- Legacy: find change points, then seams, then characterization tests (assert current output), then change. Use sprout/wrap when the host is untestable.
- Review: approve when overall code health improves. Label each comment (issue/suggestion/nit/question, blocking or not). Style is settled by the linter, never blocked on by hand.
- Small PRs (size checked by script); every commit bisectable; refactor hotspots (churn × size); ratchet debt metrics; extract at the third occurrence.
- Rust: C-* checklist (C-CONV, C-GOOD-ERR, C-COMMON-TRAITS, C-SEND-SYNC, C-FEATURE), `cargo clippy -- -D warnings`. Heavy builds run on `sya-dev-01`.

### 4.5 Testing (`testing`)
Sources: superpowers TDD ; https://github.com/currents-dev/playwright-best-practices-skill ; https://playwright.dev/docs/best-practices ; https://playwright.dev/docs/test-retries ; https://martinfowler.com/articles/practical-test-pyramid.html ; https://kentcdodds.com/blog/write-tests ; https://stryker-mutator.io/docs/stryker-js/configuration/ ; https://fsharpforfunandprofit.com/posts/property-based-testing-2/ ; https://hypothesis.readthedocs.io/ ; https://testing.googleblog.com/2016/05/flaky-tests-at-google-and-how-we.html *(comments only)*.
- Red before green, failing for the expected reason. Run the full suite afterwards and name every failure.
- Push each test to the lowest level that can carry it. Mostly integration tests. Mock only boundaries you do not own. No 100% coverage target.
- Mutation testing on critical code (thresholds 80/60, `break` set), incremental on the diff.
- Property tests name one of Wlaschin's 7 patterns. Every serializer has a round-trip property. No tautological assertions.
- Playwright: role locators, web-first assertions, `no-floating-promises`, an auth setup project, `trace: on-first-retry`, sharding. Retries detect flakiness, they do not hide it: quarantine plus a ticket.
- Project instruction files state the command to run one test file.

### 4.6 Debug and performance (`debug`, `perf`)
Sources: superpowers systematic-debugging ; https://github.com/ChromeDevTools/chrome-devtools-mcp/tree/main/skills (63.5k) ; https://github.com/addyosmani/web-quality-skills ; https://github.com/supabase/agent-skills ; https://git-scm.com/docs/git-bisect ; https://www.postgresql.org/docs/current/using-explain.html ; https://www.brendangregg.com/usemethod.html ; https://nnethercote.github.io/perf-book/ ; https://web.dev/articles/vitals. Counter-example: wshobson debugging-strategies (tessl score 52%).
- Stop after 3 failed fixes. Use `git bisect run` when a good version exists. Bisect polluting tests by script. Wait on conditions, never `sleep`. Fix at the origin.
- Measure before and after on the same build. No CWV verdict without runtime data. p75 thresholds: LCP ≤ 2.5s, INP ≤ 200ms, CLS ≤ 0.1.
- LCP resource in the initial HTML and never lazy. Split INP into its phases. Attribute CLS to its source. Collect RUM with `web-vitals`.
- Memory leaks: 3 heap snapshots with the action repeated 10x, follow retainers, never read a raw `.heapsnapshot`.
- Postgres: `EXPLAIN (ANALYZE, BUFFERS)`; `pg_stat_statements` sorted by total time; index every foreign key; batch instead of N+1; keyset pagination; pooler and short transactions.
- Backend: USE table before profiling; sampled flame graph. Rust: release build with debuginfo, criterion.

### 4.7 Frontend UI (`frontend-ui`)
Sources: https://github.com/anthropics/skills/blob/main/skills/frontend-design/SKILL.md ; https://github.com/pbakaus/impeccable (126k) ; https://github.com/nextlevelbuilder/ui-ux-pro-max-skill ; https://github.com/vercel-labs/web-interface-guidelines ; https://github.com/vercel-labs/agent-skills (35.9k) ; https://github.com/ibelick/skills ; https://github.com/emilkowalski/skills ; https://github.com/shadcn-ui/ui ; https://www.radix-ui.com/colors ; https://practicaltypography.com/ ; https://www.refactoringui.com/ (paid, rewrite only).
- Token plan before building (4-6 hex colours, 1-2 font families, layout), reviewed against the brief.
- Generated-design tells caught by grep: cream plus terracotta, identical cards, ALL-CAPS eyebrows, `→` on buttons, purple-blue gradients.
- PRODUCT.md and DESIGN.md read before any UI task.
- Design every state: empty, loading (skeleton at final dimensions), error with recovery, long content.
- Motion: only transform and opacity, no `transition: all`, feedback ≤ 200ms, ease-out under 300ms, reduced-motion respected, one orchestrated moment per page.
- Typography: ~65ch measure, `text-wrap: balance` on headings, `tabular-nums`, ≤ 2 families. Colour from role-based scales, one accent, no literal hex outside tokens. `h-dvh`, fixed z-index scale.
- Check at 390/768/1440 in light and dark, with no horizontal scroll. Review findings carry line, reason, fix and P0-P3. State lives in the URL. Format with `Intl`.
- Next.js: `next/image`, `next/link`, metadata API (from the user's rules).

### 4.8 Accessibility and UX (`a11y-ux`)
Sources: https://tessl.io/registry/skills/github/addyosmani/agent-skills/accessibility-engineering ; https://github.com/Community-Access/accessibility-agents ; https://www.w3.org/TR/WCAG22/ ; https://www.w3.org/WAI/ARIA/apg/patterns/ ; https://github.com/dequelabs/axe-core ; https://www.nngroup.com/articles/ten-usability-heuristics/.
- Pinned axe and pa11y; the script fails when a report is missing. Severity triage; done means 0 Critical and 0 Serious; anything not tested is marked "manual".
- Native HTML before ARIA. Contrast 4.5:1 for text, 3:1 for large text and UI parts. Targets ≥ 24px (44px on mobile). Focus visible and not obscured (2.4.11).
- Dialogs trap focus, close on Escape and return focus. Composite widgets follow the APG keyboard contract.
- Reflow at 320px and 200% zoom, forced-colors mode, `aria-live` on toasts, alternatives to drag (2.5.7), no redundant entry (3.3.7), accessible authentication (3.3.8), consistent help (3.2.6).
- Forms: error next to the field, focus on the first error, `aria-invalid` and `aria-describedby`, `autocomplete`, paste allowed, submit not pre-disabled, input ≥ 16px.
- UX writing: specific action labels, errors that say how to fix, meaningful link text. Nielsen severity 0-4 per screen.

### 4.9 Backend and data (`backend-data`)
Sources: https://github.com/supabase/agent-skills ; https://supabase.com/docs/guides/database/postgres/row-level-security ; https://supabase.com/docs/guides/getting-started/ai-prompts/database-create-migration ; https://github.com/stripe/ai ; https://docs.stripe.com/webhooks ; https://github.com/ankane/strong_migrations ; https://github.com/sbdchd/squawk ; https://docs.gitlab.com/development/database/avoiding_downtime_in_migrations ; https://docs.stripe.com/api/idempotent_requests *(not re-read)* ; https://brandur.org/idempotency-keys *(not re-read)* ; https://microservices.io/patterns/data/transactional-outbox.html *(not re-read)*.
- `CREATE INDEX CONCURRENTLY`; constraints added `NOT VALID` then validated; unique constraints `USING INDEX`; SET NOT NULL through a CHECK; expand/contract for renames and type changes; drops in two deploys; batched backfills; `lock_timeout` with retries; bigint or identity, jsonb, text.
- Supabase migrations named `YYYYMMDDHHmmss_x.sql`. RLS on every exposed table. One policy per role and operation, with a `to` clause. Use `(select auth.uid())` and index the columns policies filter on. `security definer` functions set `search_path=''`. Views use `security_invoker`. `createServerClient` on the server, never `service_role` on the client.
- Stripe: Checkout Sessions and SetupIntents, no `payment_method_types`, StripeClient instead of a global key, restricted keys. Fulfil in the webhook only. `constructEvent` on the raw body, respond 2xx fast, dedupe on `event.id`, subscribe only to the handled events. Idempotency-Key derived from the business operation. Amounts in integer cents, Price IDs from env vars.
- Outbox written in the same transaction; idempotent consumers; an `idempotency_keys` table where the same key with a different body returns 409/422.

### 4.10 LLM apps (`llm-apps`)
Sources: https://github.com/anthropics/skills (claude-api, mcp-builder) ; https://github.com/anthropics/claude-cookbooks ; https://github.com/openai/openai-cookbook ; https://www.anthropic.com/engineering/building-effective-agents ; https://www.anthropic.com/news/contextual-retrieval ; https://docs.anthropic.com/en/docs/build-with-claude/prompt-caching ; https://genai.owasp.org/llm-top-10/ ; https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/ ; https://github.com/promptfoo/promptfoo ; https://hamel.dev/blog/posts/evals/ ; https://github.com/confident-ai/deepeval ; https://modelcontextprotocol.io/specification.
- Start with the simplest workflow; add an agent loop only when an eval shows it is needed. Bound every loop by turns, tokens and time.
- Tools have strict schemas and descriptions; tool errors come back as `is_error`. Destructive tools need confirmation.
- Never combine private data, untrusted content and an exfiltration channel in one agent (lethal trifecta). Untrusted content is delimited and kept out of the system prompt. LLM output is validated by schema and never executed.
- Native structured outputs. Caching with a stable prefix, checked with `cache_read_input_tokens > 0`. Log tokens and cost per call. Pin exact model IDs. Prompts live in versioned files.
- Evals: error analysis on 50-100 traces first; deterministic assertions; a binary LLM judge calibrated against human labels; a regression gate in CI; red-teaming.
- RAG: hybrid search, then rerank, with contextual chunks. Measure retrieval and generation separately. Cite sources or refuse. Filter by permissions at retrieval time.

### 4.11 CI/CD and infrastructure (`ci-cd`, `infra`)
Sources: https://github.com/antonbabenko/terraform-skill ; https://github.com/hashicorp/agent-skills ; https://github.com/akin-ozer/cc-devops-skills ; https://github.com/Jeffallan/claude-skills ; https://github.com/github/awesome-copilot/tree/main/instructions ; https://docs.github.com/en/actions/reference/security/secure-use ; https://github.com/zizmorcore/zizmor ; https://github.com/rhysd/actionlint ; https://docs.docker.com/build/building/best-practices/ *(not re-read)* ; https://kubernetes.io/docs/concepts/configuration/overview/ *(not re-read)* ; https://sre.google/workbook/canarying-releases/ *(not re-read)* ; https://slsa.dev/spec/v1.0/ *(not re-read)*.
- Actions pinned by SHA with a version comment. Top-level `permissions`. No untrusted expressions in `run:`. No `pull_request_target` checking out PR code. OIDC instead of long-lived keys. Secrets hold one value each. `concurrency`, `timeout-minutes`, protected environments. actionlint and zizmor green.
- Releases generated from commits; provenance attestations; promote the same image digest instead of rebuilding.
- Canary with stop thresholds fixed before rollout. Migrations compatible with N-1 (this links to `backend-data`).
- Docker: multi-stage, pinned base image (digest in prod), non-root, `--mount=type=secret`, `.dockerignore`, layers ordered for cache, trivy fails on fixable CRITICAL/HIGH.
- Terraform: fmt, validate, tflint, `plan -out`, and apply only the reviewed plan. Every change states assumptions, risk, validation and rollback. Remote state with locking (`use_lockfile` from 1.10). `for_each` with `moved` blocks. Typed and described variables, `write_only` from 1.11. Lock file committed. checkov. `terraform test`.
- Kubernetes: requests, memory limits, probes, a restricted securityContext, no bare pods, PDBs, `kubeconform -strict`.

### 4.12 SRE and observability (`observe`)
Sources: https://sre.google/workbook/alerting-on-slos/ ; https://sre.google/workbook/implementing-slos/ ; https://sre.google/workbook/error-budget-policy/ ; https://sre.google/sre-book/monitoring-distributed-systems/ ; https://sre.google/sre-book/postmortem-culture/ ; https://opentelemetry.io/docs/specs/otel/trace/api/ ; https://github.com/dash0hq/agent-skills ; https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html ; https://docs.pagerduty.com/ops-guides/incident-response-guide/during-an-incident. Caution: jeffallan sre-engineer gives slow-burn numbers that do not match Google's table.
- SLIs are good/valid ratios, at most 5 per service, measured close to the user, with at least two latency percentiles and a 28-day window.
- Alerts use multiple windows and burn rates: 14.4x (1h/5m), 6x (6h/30m), 1x (3d/6h), short window = 1/12 of the long one. Page on symptoms only. Every alert has a runbook.
- Error budget policy: freeze releases when the budget is spent; an incident above 20% of the budget requires a postmortem with a P0 action.
- Structured logs without interpolation or object spreads. `trace_id` in every log. OWASP fields. Never log secrets or PII; neutralise CR/LF.
- Spans: low-cardinality names, status Unset unless there is an error. UCUM units on metrics. Tail sampling. Flush on shutdown.
- Incidents: a named IC and scribe, updates about every 30 minutes, postmortem triggers defined in advance, blameless template.

### 4.13 Security (`security`)
Sources: https://github.com/trailofbits/skills (8.8k) ; https://github.com/anthropics/claude-code-security-review (7.3k) ; https://github.com/agamm/claude-code-owasp ; https://github.com/cosai-oasis/project-codeguard ; https://github.com/OWASP/CheatSheetSeries ; https://github.com/OWASP/ASVS ; https://owasp.org/Top10/ ; https://github.com/ossf/scorecard ; https://github.com/gitleaks/gitleaks ; https://github.com/semgrep/semgrep ; https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html.
- Classify by risk, not size. Report only issues the diff introduces, with confidence ≥ 0.8. Keep an explicit exclusion list. Run a false-positive pass with a source→sink path. Count callers to size the blast radius.
- Supply chain measured by script; missing data means "unassessable", never "clean". Lockfile plus `npm ci` or `--locked`. SBOM.
- Authorization checked on the server (IDOR test). Argon2id. Cookies HttpOnly, Secure and SameSite, regenerated at login. Parameterised queries. SSRF allowlist. Schema validation at every boundary. Insecure defaults fail at startup.
- gitleaks on history and diff; a leaked secret is rotated, not just deleted. No secrets in the client bundle.
- Next.js: every `"use server"` export validates its input and re-authorises; arguments bound with `.bind` are not encrypted; manual CSRF in route handlers; middleware uses allowlists.
- STRIDE threat model for every new subsystem. Every finding cites an ASVS or CWE ID. The LLM part links to `llm-apps`.

### 4.14 Mobile (`mobile`)
Sources: https://github.com/expo/skills ; https://github.com/callstackincubator/agent-skills ; https://docs.flutter.dev/ai/agent-skills *(not re-read)* ; https://docs.flutter.dev/ai/ai-rules *(not found, 404)* ; https://developer.apple.com/app-store/review/guidelines/ ; https://support.google.com/googleplay/android-developer/answer/11926878.
- Measure, optimise, re-measure, roll back if no gain. Memoise only after profiling. FlashList instead of ScrollView for lists. Read the library version before advising. Release bundle measured against a baseline. No barrel imports. R8 enabled. Cold-start TTI. Reanimated worklets. 16 KB alignment.
- targetSdk ≥ 36. `PrivacyInfo.xcprivacy` declares required-reason APIs. Staged OTA updates gated on crash rate. Upgrades follow the template diff and must pass `expo-doctor`. React Native Testing Library. Network data goes through a cache layer.
- MASVS was not researched.

### 4.15 Docs and GTM (`docs`, `gtm`)
Sources: https://github.com/coreyhaines31/marketingskills (66k) ; https://diataxis.fr/ ; https://github.com/canonical/copilot-collections/blob/main/skills/documentation-diataxis/SKILL.md ; https://keepachangelog.com/en/1.1.0/ ; https://github.com/googleapis/release-please ; https://developers.google.com/search/docs/appearance/ai-features ; https://llmstxt.org/ ; https://github.com/errata-ai/vale ; https://developers.google.com/style ; https://github.com/stoplightio/spectral ; https://github.com/AgriciDaniel/claude-seo.
- One Diátaxis type per page. Tutorials pin versions and have checkpoints. How-tos have a goal and prerequisites. README has a checklist and a quickstart run in CI. Docs change in the same PR when env vars, routes or interfaces change.
- Keep a Changelog, or release-please if the repo uses Conventional Commits. Every breaking change has migration steps. OpenAPI linted by Spectral. Vale with the Google style. markdownlint.
- GEO: Google requires no `llms.txt`; the conditions are indexing, snippet eligibility and crawlability. Publish `llms.txt` for developer docs anyway. Technical SEO per page: unique title, 1 H1, canonical, sitemap.
- Copy: a brief first (page type, single action, audience, objections, traffic source); 3 tests (picturable, falsifiable, swap test); when rewriting, keep the author's voice. Pricing: value-based, decide the 3 axes. Launch: ORB channels, staged.

### 4.16 Skills ecosystem (`skill-authoring`)
Sources: https://agentskills.io/specification ; https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md ; https://github.com/obra/superpowers ; https://github.com/hesreallyhim/awesome-claude-code ; https://github.com/PatrickJS/awesome-cursorrules ; https://agents.md.
- `name` matches `[a-z0-9-]{1,64}` and equals the folder name. Description ≤ 1024 characters. Body < 500 lines (house target ~100). References one level deep, with a table of contents above 300 lines. Every link carries its reading condition.
- Behaviour evals compared with a baseline. Remove assertions that do not discriminate. Snapshot the skill before iterating. Trigger evals: 20 realistic queries, 3 runs each, held-out score.
- Declare `allowed-tools` and `compatibility` on hubs that ship scripts. The build is idempotent across harnesses.

### 4.17 Not covered yet (must source before writing)
- Maintenance: Renovate, Dependabot, `npm outdated` / `cargo outdated`.
- Privacy: https://www.cnil.fr/fr/guide-rgpd-du-developpeur and the OWASP Top 10 Privacy Risks.
- i18n: next-intl, W3C Internationalization.
- Caching and message queues.
- OWASP MASVS.
- Re-read every source marked *(not re-read)* before quoting it.

## 5. Skill mechanisms to adopt

1. **Progressive disclosure in 3 levels** (agentskills.io): metadata (~100 tokens) is always loaded; the body (< 5k tokens) loads on activation; references and scripts load on demand. In house terms: `SKILL.md` maps the task to a reference with an explicit condition, using symptom → file tables (Callstack, currents-dev).
2. **Hub-and-spoke descriptions** (claude-seo, supabase): start with the action, list the concrete signals once, and add "Not for …" near-miss exclusions. They may be a little pushy against under-triggering (skill-creator), but the trigger eval decides.
3. **Scripts as oracle**: deterministic checks run without loading the code into context, with non-zero exit codes on missing data (trailofbits, addyosmani). `setup_tools`-style detection degrades cleanly when a tool is absent (akin-ozer).
4. **Done checklist**: every line pairs a claim with a command or grep. `verify` reads the active hub's `checklist.md`. Untested items are marked "manual" (addyosmani).
5. **Rationalisation tables and red flags** (superpowers, trailofbits): excuse → why it is wrong → action. They are the target of pressure evals.
6. **Evals**:
   - `evals/evals.json` follows skill-creator: id, prompt, files, named assertions. Run with and without the skill in the same round, produce `grading.json` and `benchmark.json`.
   - Code-based graders first; an LLM judge only for subjective criteria, and allowed to answer "Unknown" (Anthropic evals article).
   - Saturated evals move to `evals/regression/`.
   - Report pass@k or pass^k.
   - `evals/triggers.json`: 8-10 positives plus 8-10 near-misses, 60/40 split, 3 runs, at most 5 iterations on the description.
   - The build fails when a hub has no evals (this extends ADR 0034).
7. **Triggering**: auto only through file globs, imports or intent words, kept under the measured budget. Explicit for meta and rare workflows (`gtm`, `skill-authoring`, `glow-up`, `org`). A harness Stop hook can enforce `verify` in unattended runs, with a git hook as the fallback.
8. **Fresh-context agents** for review and security, with their prompts kept in separate files (superpowers `code-reviewer.md`). Read-only tools and a cheap model for mechanical work.
9. **Validation in the build**: `validate-skill.sh` checks names, lengths, link targets, reference depth and capital-letter emphasis. Snippets in references are checked as well (terraform-skill `check_snippets.py`).
10. **Versioned rules**: pin tool and API versions with a date in references (stripe-best-practices, terraform version matrix).

ADR needed before batch 1: amend the auto-invocation rule (§3.1 budget), add `src/_stacks/` with build-time copying, and add the eval harness with its run command (`bin/tomorrow-skills eval <hub>`).

## 6. Ordered batches

One batch = one PR = one hub (or tooling unit) proven by its evals and by a green `check`.

0. **ADR + `skill-authoring`**: amend `skill-writing.md`, add `validate-skill.sh`, the eval runner (behaviour plus triggers), `src/_stacks/` copying in the build.
1. **`verify`**: strengthen it, add the claims/evidence reference, `diff-after-agent.sh`, first evals.
2. **`work`**: the new cross-cutting hub (delegation, context, autonomy, anti-overengineering); absorbs `retro` and `status` as references.
3. **`commit`**: bisect script, evals for structure/behaviour separation.
4. **`testing`**: absorbs `tdd`; stacks nextjs-vitest, supabase, stripe, rust.
5. **`debug`**: auto, bisect and polluter scripts.
6. **`code-quality`**: absorbs `review` and `legacy`; Rust C-* reference.
7. **`security`**: auto, Next.js DAL and server actions, Supabase, Stripe; trapped-diff evals.
8. **`backend-data`**: squawk, RLS checks, Stripe webhook evals.
9. **`frontend-ui`**: absorbs `ui`; slop-lint; Tailwind/shadcn and Next.js stacks.
10. **`a11y-ux`**: audit script, HTML fixtures.
11. **`architecture`**: absorbs `adr` and `design`; Spectral API lint.
12. **`product-framing`**: absorbs frame, grill, spec, to-tickets, ready, triage.
13. **`perf`**
14. **`docs`**
15. **`ci-cd`**: absorbs the setup part of `devops`.
16. **`llm-apps`**
17. **`observe`**
18. **`infra`**
19. **`product-analytics`**
20. **`mobile`**
21. **`gtm`**
22. **`maintenance`**: after its sources are researched.
23. **`privacy`**: after the CNIL research.

Before each release, run one real session per harness (ADR 0036). Codex remains unproven until then.
