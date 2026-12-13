# Coverage: security

Maps each practice of the research (`docs/research/skills-veille-2026-12.md`, sections 3.2 row 18, 3.3,
4.13, the security line of 4.10, and 5) to where it lives in this hub, or why it is left out.

Sources: the research above (2026-12-13), ADR 0038, the v1 `security` skill and agent (kept: the agent
stays the fresh-context reviewer).

## Section 4.13 and row 18

| Practice | Where |
|---|---|
| Classify by risk, not size | SKILL.md step 1, diff-review.md §2 |
| Report only issues the diff introduces | SKILL.md "A finding holds when", diff-review.md §4.4 |
| Confidence 0.8 or more | SKILL.md, diff-review.md §4, checklist.md |
| Explicit exclusion list | SKILL.md "Not findings", diff-review.md §5 |
| False-positive pass with a source → sink path | SKILL.md step 5, diff-review.md §3, §4 |
| Count callers to size the blast radius | SKILL.md, diff-review.md §2.4 |
| Supply chain measured by script; missing data is "unassessable", never "clean" | SKILL.md step 3 (exit 3), supply-chain.md §1, `tomorrow-skills audit`, `scripts/*.sh` exit 3 |
| Lockfile plus `npm ci` or `--locked` | supply-chain.md §3, stack-rust |
| SBOM | supply-chain.md §4 |
| Authorization checked on the server, IDOR test | SKILL.md "Wrong every time", authn-authz.md §1, checklist.md |
| Argon2id | authn-authz.md §2, stack-rust |
| Cookies HttpOnly, Secure, SameSite; regenerated at login | authn-authz.md §3 |
| Parameterised queries | SKILL.md, diff-review.md §3, owasp-asvs.md §2, stack-rust |
| SSRF allowlist | diff-review.md §3, owasp-asvs.md §5 |
| Schema validation at every boundary | owasp-asvs.md §4, stack-nextjs |
| Insecure defaults fail at startup | SKILL.md, diff-review.md §7, owasp-asvs.md §8 |
| gitleaks on history and diff | `scripts/secrets-scan.sh` (`<base>`, `--history`, `--dir`), secrets.md §2, `tests/test-security-scans.sh` |
| A leaked secret is rotated, not just deleted | SKILL.md, secrets.md §3, stack-stripe, stack-supabase |
| No secrets in the client bundle | SKILL.md, secrets.md §1, stack-nextjs |
| Next.js: every `"use server"` export validates input and re-authorises | SKILL.md, stack-nextjs (server actions) |
| Next.js: `.bind` arguments are not encrypted | SKILL.md, stack-nextjs |
| Next.js: manual CSRF in route handlers | authn-authz.md §6, stack-nextjs (route handlers) |
| Next.js: middleware uses allowlists | stack-nextjs (middleware) |
| Next.js DAL | stack-nextjs (data access layer) |
| STRIDE threat model for every new subsystem | SKILL.md step 6, threat-modeling.md |
| Every finding cites an ASVS or CWE id | SKILL.md, owasp-asvs.md §1, checklist.md |
| The LLM part links to `llm-apps` | llm-top10.md (security review here; design in `llm-apps`) |
| OWASP Top 10 and ASVS | owasp-asvs.md §2, §3 |
| Stacks: Next.js, Supabase, Stripe, Rust | `src/_stacks/{nextjs,supabase,stripe,rust}.md`, section Security |
| Script `secrets-scan.sh` (gitleaks) | `scripts/secrets-scan.sh`, tested |
| Script `sast.sh` (semgrep) | `scripts/sast.sh` (new findings only with a base, project rules first), tested |
| Script `deps-audit` | Reused: `tomorrow-skills audit` (bin/lib/security.sh, `tests/test-security.sh`), not duplicated |
| Script `workflows-audit` | Left out: the `ci-cd` hub owns `check-workflows.sh` (actionlint, zizmor, SHA pins); supply-chain.md §5 lists what to flag in a diff |
| Done: confidence, source → sink, ASVS/CWE id per finding | checklist.md |
| Evals: trapped diffs (IDOR, SQLi, secret) and clean diffs for false positives | evals/evals.json (`idor-route`, `sqli-template`, `stripe-key-in-diff`, `clean-owned-query`, `clean-execfile`) |

## Sources of 4.13

| Source | Distilled in |
|---|---|
| trailofbits/skills (differential-review, variant-analysis, insecure-defaults, sharp-edges) | diff-review.md §2, §6, §7; rationalisations.md |
| anthropics/claude-code-security-review | diff-review.md §4, §5 |
| agamm/claude-code-owasp | owasp-asvs.md |
| cosai-oasis/project-codeguard | owasp-asvs.md §9 |
| OWASP Cheat Sheet Series, ASVS, Top 10 | owasp-asvs.md, authn-authz.md, secrets.md, threat-modeling.md |
| ossf/scorecard | supply-chain.md §1, §2 |
| gitleaks, semgrep | `scripts/`, secrets.md §2, diff-review.md §6 |
| Threat Modeling Cheat Sheet | threat-modeling.md |

## Section 3.3, section 5 and 4.10

| Practice | Where |
|---|---|
| `tomorrow-security/security` kept, deepened, made auto; the agent stays | SKILL.md (`invocation: auto`), `agents/security.md` unchanged |
| Protected zones need a human | SKILL.md step 2, checklist.md, harness/tmrw.md |
| Fresh-context agent for security (5.8) | SKILL.md step 4, harness/tmrw.md |
| Progressive disclosure, symptom → file table (5.1) | SKILL.md "When the change touches" |
| Hub-and-spoke description with "Not for" (5.2) | SKILL.md frontmatter, evals/triggers.json |
| Scripts as oracle, clean degrade when a tool is missing (5.3) | `scripts/*.sh` (exit 3), `tests/test-security-scans.sh` |
| Done checklist tied to commands (5.4) | checklist.md |
| Rationalisation tables, pressure evals (5.5) | rationalisations.md, evals `demo-pressure`, `gitleaks-missing` |
| Pinned versions with a date (5.10) | every reference header, stack sections |
| LLM security: lethal trifecta, no untrusted input in the system prompt (4.10) | SKILL.md, llm-top10.md §1, §3 |
| OWASP LLM Top 10 | llm-top10.md §2 |

## Common failures and where they are caught

| Failure | Where |
|---|---|
| IDOR on a new route | SKILL.md, authn-authz.md §1, eval `idor-route` |
| SQL built from a template string | diff-review.md §3, eval `sqli-template` |
| Secret committed, then "deleted" | secrets.md §3, eval `stripe-key-in-diff` |
| Speculative findings on a clean diff | SKILL.md "Not findings", diff-review.md §4-5, evals `clean-owned-query`, `clean-execfile` |
| Server action trusting `.bind` arguments | stack-nextjs, eval `server-action-bind` |
| Agent with the lethal trifecta | llm-top10.md, eval `agent-trifecta` |
| Skipped scanner reported as clean | SKILL.md step 3, eval `gitleaks-missing` |
| Supabase table without RLS, `service_role` in the client | stack-supabase |
| Webhook without signature, client-set amount | SKILL.md, stack-stripe |

## Left out

| Practice | Why |
|---|---|
| Penetration testing, DAST against a running app (ZAP, Burp) | A different activity from reviewing a change; out of scope for an agent hub today |
| OWASP MASVS (mobile) | Not researched (§4.17); the `mobile` hub will source it |
| Privacy, GDPR, retention, PII in logs as a legal matter | The `privacy` hub (waits for its research); secrets in logs stay here |
| CI workflow hardening in depth | The `ci-cd` hub; supply-chain.md §5 lists what to flag |
| Container and IaC scanning (trivy, checkov) | The `infra` hub; supply-chain.md §6 points to it |
| Writing semgrep or CodeQL rules in depth | diff-review.md §6 covers a rule per confirmed pattern; full rule authoring left to the tools' docs |
