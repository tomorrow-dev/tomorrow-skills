# Diff review: few findings, each one proved

Read for any security review of a change, and when triaging findings from a scanner or a subagent.

Sources (read 2026-12-13): anthropics/claude-code-security-review <https://github.com/anthropics/claude-code-security-review>
(hard exclusions, confidence scoring, false-positive filtering pass); trailofbits/skills
<https://github.com/trailofbits/skills> `differential-review` (risk classification, blast radius by caller count),
`variant-analysis`, `insecure-defaults`, `sharp-edges`; OWASP Code Review Guide
<https://owasp.org/www-project-code-review-guide/>; research `skills-veille-2026-12.md` §4.13.

## 1. Why so strict

A security review that lists twenty "potential issues" gets skimmed, and the one real IDOR drowns. Every
finding costs the author an investigation. So the bar for reporting is a proof, not a pattern match, and
a clean diff is allowed to come back clean.

## 2. Pin and classify

1. Base and diff: `git merge-base origin/main HEAD` (or the base given), then `git diff <base>...HEAD`
   plus `git diff HEAD` and untracked files. An empty diff is a question, not a pass.
2. Classify each changed file by risk, not by line count:
   - **High**: authentication, sessions, authorization checks, crypto, payment and webhook handlers,
     database queries built from input, file and path handling, deserialization, process execution,
     outbound requests to URLs from input, CI and deploy config, dependency manifests, LLM tool wiring.
   - **Medium**: input validation schemas, API routes that only read, config loading, error handling.
   - **Low**: UI copy, styles, docs, tests (unless they hold real credentials).
3. Read the code around the high-risk hunks: the callers, the middleware or layout that runs first, the
   schema, the policy. Most bugs live in what the change connects to, not in the changed lines.
4. **Blast radius**: count the callers of each changed function (`grep -rn 'fnName(' src | wc -l`, or the
   language server). A weakened check in a helper with forty callers is forty findings' worth of risk.

## 3. Sources and sinks

A source is data an attacker controls: request params, body, headers, cookies, path segments, uploaded
files and their names, webhook payloads, queue messages, environment of a CI fork, data read back from a
store that users write, model output. A sink is where that data can do harm:

| Sink | CWE | Safe form |
|---|---|---|
| SQL string | CWE-89 | Parameterised query or query builder with bound values |
| Shell command | CWE-78 | `execFile`/`Command::new` with an argument array, no shell, `--` before user args |
| HTML, `dangerouslySetInnerHTML`, `v-html`, a template's `safe` filter | CWE-79 | Framework escaping; sanitise (DOMPurify) when HTML is the point |
| File path | CWE-22 | Resolve under a fixed root, reject `..` after normalising, allowlist names |
| Outbound URL fetch | CWE-918 | Allowlist of hosts, block private and link-local ranges after DNS resolution, no redirects to them |
| Redirect target | CWE-601 | Relative paths or an allowlist |
| Deserializer (`pickle`, `yaml.load`, Java, `unserialize`) | CWE-502 | Safe loaders, schema-validated JSON |
| Object merge from input (`Object.assign`, lodash `merge`) | CWE-1321, CWE-915 | Pick allowed fields; schema validation strips the rest |
| `eval`, `new Function`, dynamic `require`/`import` | CWE-94 | Remove; a lookup table |
| Database lookup by id | CWE-639 | Filter by the caller's id or tenant in the same query |
| Model prompt with tools | LLM01, LLM06 | See [LLM top 10](llm-top10.md) |

A finding states the path: `req.query.email` (`app/api/users/route.ts:12`) → template string → `db.query`
(`:14`), no validation between. If you cannot write that line, you do not have a finding yet.

## 4. The false-positive pass

For each candidate, before reporting it, try to kill it:

1. Is the source really attacker-controlled here? (A constant, a server-generated id, an admin-only
   config file is not.)
2. Does a check upstream stop it: middleware, a schema, an ORM that parameterises, a framework that
   escapes, an RLS policy, a type that cannot hold the payload?
3. Is it reachable: exported, routed, called with that input?
4. Did the diff introduce or expose it? A pre-existing bug goes in a separate "seen, not introduced" note.
5. Is it on the exclusion list below?

Then score your confidence that it is exploitable as described: 0.9 or more, you traced it end to end and
could write the request; 0.8, the path is clear but one link is inferred (say which); below 0.8, drop it or
ask the one question that would settle it. Report only 0.8 and above.

## 5. Exclusions

Not reported unless the diff makes them concretely exploitable, with a path and an attacker:

- denial of service and resource exhaustion in general; missing rate limits (report it only on a
  credential or payment endpoint the diff adds, where brute force or card testing is the attack);
- missing audit logs, missing security headers as such, hardening wishes, "consider using X";
- memory safety issues in memory-safe languages (Rust outside `unsafe`, Go, Java, TypeScript);
- findings in tests, fixtures, examples and docs, unless they hold a real credential;
- regex DoS without a demonstrated catastrophic pattern on attacker input;
- log injection or spoofing; SSRF where the input only controls the path on a fixed host;
- theoretical timing side channels on non-secret comparisons;
- outdated dependencies the code does not reach (the audit lists them; reachability decides);
- client-side checks missing when the server enforces the rule anyway;
- secrets that are public by design (publishable keys, Supabase anon key, `NEXT_PUBLIC_` analytics ids).

## 6. Variant analysis

A confirmed finding is a pattern. Search the codebase for its siblings before closing: the same unsafe
call (`grep -rn 'db.query(' --include='*.ts' .`), the same missing ownership filter on other routes of the
same resource, the same helper used elsewhere. A semgrep rule written for the pattern
(`scripts/sast.sh` picks up a project `.semgrep.yml`) keeps it from coming back.

## 7. Insecure defaults and sharp edges

- Fail closed: a missing secret, an unknown role, a failed policy lookup refuses; it does not fall back
  to "allow" or to a default key. The app refuses to start without its required secrets.
- Debug, verbose errors, permissive CORS (`*` with credentials), sample admin accounts: off by default.
- APIs that are easy to misuse are findings when misused: `jwt.decode` instead of `verify`, `Math.random`
  for tokens, `==` on secrets, `yaml.load`, `algorithms` not pinned in JWT verification.

## 8. Writing it up

For each kept finding: where (`file:line`), the attack in one or two sentences (who, what input, what they
gain), source → sink, severity, confidence, CWE or ASVS id, the smallest fix, and how to test it (the
request that should now fail). Then: what you checked and found clean, what is unassessed and why
(a scan skipped, code you could not read). No verdict template is imposed; the `security` agent opens
with `VERDICT: block` or `VERDICT: ok` because a harness reads it.

## Worked examples

**Kept.** Diff adds `GET /api/invoices/[id]` that checks a session exists, then
`prisma.invoice.findUnique({ where: { id: params.id } })`. Source: the path segment. Sink: the lookup.
Nothing ties the invoice to the caller. Any logged-in user enumerates ids and reads other customers'
invoices. High, confidence 0.9, CWE-639. Fix: `findFirst({ where: { id, customerId: session.user.id } })`
and 404 on miss. Test: user B requests user A's invoice id, expects 404.

**Dropped.** Diff adds `execFile('git', ['log', '--format=%H', '--', file])` where `file` comes from the
request. Argument array, no shell, `--` before the path: no command injection. Path traversal? `git log`
only reads history inside the repository. Dropped, reason noted.

**Dropped.** Diff adds a search endpoint without a rate limit. No credential, no payment, no costly
upstream: exclusion list. Not reported.

## Red flags in your own review

- "Potential", "could", "might" with no source → sink line.
- More than five findings on a small diff: you are listing patterns, not attacks.
- A finding you did not re-read the code for after the subagent raised it.
- "Clean" for an area a scan skipped.
