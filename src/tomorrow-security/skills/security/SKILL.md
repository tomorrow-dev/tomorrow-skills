---
name: security
description: Find the security problems a change introduces and say what blocks the merge - a diff review that keeps only exploitable findings (confidence 0.8 or more, a source-to-sink path, a CWE or ASVS id), secrets, dependencies and supply chain, authentication and authorization, a STRIDE threat model for a new subsystem, and LLM risks (prompt injection, excessive agency). Use when a change touches login, sessions, roles or ownership checks, user input reaching SQL, a shell, HTML, files or URLs, secrets or .env, dependencies or lockfiles, webhooks or payments, Next.js server actions or route handlers, Supabase policies or keys, or an LLM with tools; and on "sécurité", "audit de sécurité", "is this safe?", "leaked key", "threat model". Not for writing tests (testing), a readability review (code-quality), CI workflow setup (ci-cd), GDPR and consent (privacy), designing prompts or RAG (llm-apps), or speeding up an auth query (perf).
invocation: auto
stacks: [nextjs, supabase, stripe, rust]
---

# Security

An attacker needs one path you missed; a reviewer drowning in maybes misses the real one. So this check
looks from outside, with eyes that did not write the code, and reports few findings, each one proved.

**No secret committed.** Credentials live in the environment or a secret store.
**No "done" without proof.** The checks ran in this session and their output says they pass.

## Steps

1. **Pin the change**: a base and a non-empty diff (`git diff <base>...HEAD` plus the worktree). Classify
   by risk, not size: a one-line change to an auth check outranks a 500-line UI diff. Done when you can
   name the trust boundaries the diff touches (request, webhook, file, model output, env).
2. **Protected zones.** `tomorrow-skills protected <base>`: any hit needs a human to approve the merge.
   Done when you have named each hit and why it is protected, or seen none.
3. **Scans, as the oracle.** `scripts/secrets-scan.sh <base>` (gitleaks), `scripts/sast.sh <base>`
   (semgrep, new findings only), `tomorrow-skills audit` (dependencies). Exit 3 means the tool is missing:
   that area is unassessed, never clean. Done when each scan exited 0 or its findings are triaged.
4. **Review in a fresh context**: the `security` subagent where the harness has one, else
   `tomorrow-skills review <base> --agent security`. Give it the base, the risky paths and the boundaries.
   Done when its report is back.
5. **Triage every finding**, yours and the agent's, through the false-positive pass below. Done when each
   one is kept with its proof or dropped with its reason.
6. **New subsystem, new trust boundary, or new data store?** A STRIDE pass before the code:
   [threat modeling](references/threat-modeling.md). Done when each STRIDE letter has a mitigation or an
   accepted risk with an owner.
7. **Report**: what blocks, what to fix soon, what was checked and found clean, what was unassessed.
   Done when someone could decide the merge from the report alone.

## A finding holds when

- the diff introduces or exposes it (pre-existing issues go in a separate note);
- you traced the path **source → sink**: which input, through which lines (`file:line`), to which
  dangerous call, with no check on the way that stops it;
- an attacker you can name (anonymous, any logged-in user, another tenant) can drive it;
- your confidence is 0.8 or more after trying to disprove it; below that, drop it or ask one question;
- it carries a CWE or ASVS id and the smallest fix.

Count the callers of a changed function to size the blast radius. Found one bug? Grep for the same
pattern elsewhere (variant analysis). Method, exclusions and worked examples:
[diff review](references/diff-review.md).

**Not findings** unless the diff makes them exploitable: missing rate limits or audit logs, generic
denial of service, hardening wishes, memory safety in a memory-safe language, test-only code, theoretical
timing leaks, outdated-but-unreachable dependencies. A clean diff gets "nothing blocks", not invented risk.

## Severity

- **Critical:** exploitable from outside without credentials, or reaches other users' data or money.
- **High:** exploitable by any logged-in user, or with a plausible foothold.
- **Medium and low:** needs an unlikely chain, or defence in depth.

Critical and high block the merge; an exception needs a human, in writing.

## Wrong every time

- Authorization decided on the client, or a record fetched by id without checking it belongs to the
  caller (IDOR, CWE-639). Check ownership on the server, in the query.
- Input concatenated into SQL, a shell, HTML or a path (CWE-89, 78, 79, 22). Parameterise, pass argument
  arrays, encode on output, resolve paths under a root.
- A secret in code, logs, URLs or the client bundle (`NEXT_PUBLIC_*`, CWE-798). A leaked secret is
  rotated first, then removed from history; deleting the line is not enough.
- A webhook trusted without its signature, a price or amount taken from the client.
- A `"use server"` function that does not validate its input and re-check the session and ownership:
  it is a public endpoint, and arguments passed with `.bind` reach it unencrypted.
- A Supabase table without RLS, or the `service_role` key outside the server.
- An LLM that reads untrusted content, holds private data and can send data out (the lethal trifecta).
- A default that is insecure: the app starts without a required secret, or debug on in production.

## When the change touches

| Area | Read |
|---|---|
| Any diff review; triaging an agent's findings | [diff review](references/diff-review.md) |
| Input handling, injection, SSRF, uploads, crypto, config; citing an id | [OWASP and ASVS](references/owasp-asvs.md) |
| Login, sessions, passwords, tokens, roles, ownership, CSRF | [authn and authz](references/authn-authz.md) |
| A key in a diff, `.env`, logs, client bundle, a leak | [secrets](references/secrets.md) |
| A new dependency, lockfile, install script, CI permissions | [supply chain](references/supply-chain.md) |
| A new subsystem, service, data store or integration | [threat modeling](references/threat-modeling.md) |
| A model call, agent tools, RAG, MCP | [LLM top 10](references/llm-top10.md) |
| Next.js, Supabase, Stripe, Rust code | `references/stack-nextjs.md`, `stack-supabase.md`, `stack-stripe.md`, `stack-rust.md`, section Security |
| Pressure to skip the check, "it's internal", "no time" | [rationalisations](references/rationalisations.md) |

Done when every line of [checklist.md](checklist.md) holds. Coverage of the research:
[coverage](references/coverage.md).
