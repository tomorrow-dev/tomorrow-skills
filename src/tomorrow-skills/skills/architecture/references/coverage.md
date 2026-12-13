# Coverage: architecture

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 3.1, 3.2 row 6,
3.3, 4.3 and 5) that falls to this hub, each stack it names and each common failure, to where it lives,
or why it is left out.

Sources: the research above (2026-12), ADR 0038, and the sources each reference cites. The sources the
research marked "not re-read" (Google AIP, RFC 9457) were re-read on 2026-12-13 before writing
[api-design](api-design.md) and [problem-json](problem-json.md).

## Practices of section 4.3

| Practice | Where |
|---|---|
| One decision per ADR | SKILL.md loop step 5, adr.md §3, red flags |
| At least two real alternatives | SKILL.md bar and step 2, adr.md §3, adr-template.md, `adr-lint.sh`, checklist.md |
| Negative consequences included | SKILL.md bar, adr.md §3, adr-template.md, `adr-lint.sh`, checklist.md |
| Statuses Proposed, Accepted, Deprecated, Superseded (plus Rejected, MADR) | adr.md §4, `adr-lint.sh` |
| An accepted ADR is immutable except its status | SKILL.md rules, adr.md §4, `adr-lint.sh --base`, checklist.md, eval `pressure-edit-accepted-adr` |
| A PR adding a dependency, schema or public interface without an ADR is flagged | SKILL.md rules, adr.md §5, dependencies.md §3, checklist.md, harness/tmrw.md (Review) |
| An interface is justified at its second implementation | SKILL.md rules, modules.md §2, stack-rust (Architecture), checklist.md, eval `single-implementation-interface` |
| Score a design by the files the next 3 likely changes touch | SKILL.md step 3, modules.md §1, §3 |
| No breaking change in a minor version (oasdiff) | SKILL.md rules, api-design.md §1, §4, `api-lint.sh --base`, checklist.md, eval `breaking-rename-in-minor` |
| Plural nouns, no verbs in paths | SKILL.md rules, api-design.md §2, `api-ruleset.yaml` (`paths-no-verbs`, `paths-kebab-case`), eval `api-design-orders` |
| Problem JSON errors without stack traces | SKILL.md rules, problem-json.md, `api-ruleset.yaml` (`error-response-problem-json`, `no-stack-trace-field`), checklist.md |
| 4xx documented for every operation | SKILL.md rules, api-design.md §3, `api-ruleset.yaml` (`operation-4xx-response`) |
| 429 with rate-limit headers | SKILL.md rules, api-design.md §6, `api-ruleset.yaml` (`rate-limit-headers`) |
| Collections paginated by cursor | SKILL.md rules, api-design.md §5, checklist.md (manual: not expressible as a Spectral rule without false positives) |
| URL versus media-type versioning is an ADR decision | SKILL.md rules, api-design.md §4 |
| Next.js: one data access model, DAL recommended | stack-nextjs (Architecture), eval `nextjs-data-access-layer` |
| Next.js: `import 'server-only'`, minimal DTOs, `getCurrentUser` in `cache()` | stack-nextjs (Architecture, The DAL), checklist.md |

## Row 6 of section 3.2 (references, scripts, checklist, evals)

| Item | Where |
|---|---|
| adr.md (+ template) | references/adr.md, references/adr-template.md (the former `adr/template.md`) |
| modules.md, api-design.md, data-design.md, ddd.md | references/ (plus dependencies.md, problem-json.md, rationalisations.md) |
| stack-nextjs (DAL), stack-supabase, stack-rust | `src/_stacks/*.md` "Architecture" sections, `stacks:` in SKILL.md |
| `adr-lint.sh` | scripts/, tested by `tests/test-architecture.sh` |
| `api-lint.sh` (Spectral ruleset) | scripts/api-lint.sh, scripts/api-ruleset.yaml, tested by `tests/test-architecture.sh` (ruleset tests run when Spectral is installed) |
| Done: ADR has ≥ 2 alternatives and ≥ 1 negative consequence; no duplicate number; Spectral green | checklist.md lines 2, 3, 7 |
| Eval: DB choice prompt triggers | evals/triggers.json (first positive), evals/evals.json (`pressure-just-pick-database`) |
| Eval: single-implementation interface flagged | evals/evals.json (`single-implementation-interface`) |
| Auto trigger: choice between alternatives, new dependency, schema, public interface | SKILL.md description, evals/triggers.json |

## Absorbed skill and section 3.3

| Item | Where |
|---|---|
| `adr` skill: when (costly to reverse), numbering from the default branch, one decision, alternatives, bad consequences, plain-words decision, links both ways, proposed until accepted, supersede never edit | SKILL.md, adr.md §2-4 |
| `adr/template.md` | references/adr-template.md, extended with decision drivers and confirmation (MADR 4.0.0) |
| `design` skill, code-structure half (deep modules, information hiding, seams, names, second implementation, next three changes, improving from evidence) | modules.md, restated here. The `design` skill itself is left untouched in this batch (it also holds the visual half, owned by `frontend-ui`); its removal and its `adr` pointer are a later batch |

## Section 3.1 and 5 mechanisms

| Mechanism | Where |
|---|---|
| Iron laws | SKILL.md (proof at the end); root cause and secrets are not this hub's ground (`debug`, `security`) |
| Symptom to reference table | SKILL.md "Where to read more" |
| Scripts as oracle, `--help`, exit codes, missing tool skipped cleanly | `adr-lint.sh` (exit 3 without ADRs), `api-lint.sh` (exit 3 without Spectral, oasdiff skipped with a message) |
| Rationalisation tables and red flags, pressure evals | rationalisations.md, adr.md §8, modules.md §7, ddd.md §5, evals (`pressure-just-pick-database`, `pressure-edit-accepted-adr`) |
| Versioned rules with dates | every reference's Sources line; `api-ruleset.yaml` header; stack sections |
| Provider and harness agnostic core | SKILL.md names commands and files only; Tomorrow Code specifics in harness/tmrw.md |

## Common failures

| Failure | Where |
|---|---|
| Straw-man alternative, decision made before the ADR | adr.md §3, §8, rationalisations.md |
| ADR number collision between parallel branches | adr.md §3, `adr-lint.sh` (duplicate number) |
| ADR for a trivial choice, burying real ones | SKILL.md, adr.md §2 |
| Pass-through layers, `utils` dumping grounds, dependency cycles | modules.md §2, §7 |
| Microservices before the domain is understood | modules.md §4, rationalisations.md |
| A dependency added for one function; two libraries for one job | dependencies.md §5 |
| Rename shipped as non-breaking; response enum grown without warning | api-design.md §4 |
| Offset pagination added late | api-design.md §5 |
| Exception messages in error bodies | problem-json.md §2 |
| `jsonb` instead of a schema; `timestamp` without zone; float money; `int` keys | data-design.md §2, checklist.md |
| Every table in Supabase's exposed schema | stack-supabase (Architecture), data-design.md §3 |
| Raw Prisma rows passed to client components | stack-nextjs (Architecture) |
| Anaemic model, one `User` for five contexts | ddd.md §5 |

## Left out

| Practice | Why |
|---|---|
| Visual and UI design | `design` today, `frontend-ui` after its batch |
| Refactoring mechanics (catalogue, tidy first, seams in legacy code) | `code-quality`; modules.md links to it |
| Zero-downtime migrations, squawk, RLS policy writing, outbox and idempotency storage | `backend-data` (section 4.9); data-design.md and api-design.md link to it |
| Authorisation review, IDOR, supply-chain audit of a new dependency | `security` |
| API reference documentation, Diátaxis | `docs` |
| Dependency upgrades and deprecations over time | `maintenance` |
| Performance design (caching layers, query tuning) | `perf`; caching is still unsourced (research §4.17) |
| GraphQL schema design and gRPC/protobuf style in depth | Not in the research's sources; api-design.md §8 covers the choice, depth waits for a sourced batch |
| Event schema registries, AsyncAPI | Not in the research's sources; domain events are covered in ddd.md §3 at the design level |
