# OWASP Top 10 and ASVS: what to check, and which id to cite

Read when the change handles input, files, outbound requests, crypto or configuration, and when a finding
needs a CWE or ASVS id.

Sources (read 2026-12-13): OWASP Top 10:2025 <https://owasp.org/Top10/>; OWASP ASVS 5.0.0 (May 2025)
<https://github.com/OWASP/ASVS>; OWASP Cheat Sheet Series <https://github.com/OWASP/CheatSheetSeries>
(Input Validation, Injection Prevention, SSRF Prevention, File Upload, Cryptographic Storage, Error Handling);
agamm/claude-code-owasp <https://github.com/agamm/claude-code-owasp>; CoSAI project-codeguard
<https://github.com/cosai-oasis/project-codeguard> (always-on rules for coding agents); MITRE CWE
<https://cwe.mitre.org/>.

## 1. Citing an id

Every finding carries one id a reader can look up:

- a **CWE** for the weakness (`CWE-639`), the default: stable, specific, tool-friendly;
- an **ASVS 5.0 requirement** (`v5.0.0-8.2.2`) when the finding is a missing control the team should
  verify everywhere. Look the number up in the ASVS before quoting it; cite the chapter (`ASVS V8
  Authorization`) when you are not sure of the requirement number. A wrong id is worse than a chapter.
- the **Top 10 category** (`A01:2025`) only as context, never alone: it is too coarse to act on.

## 2. Top 10:2025 as a review map

| Category | Look for in a diff | Typical CWE |
|---|---|---|
| A01 Broken Access Control | lookup by id without owner filter, role checked on the client, missing check on a new route, CORS with credentials and `*`, SSRF | 639, 862, 863, 918 |
| A02 Security Misconfiguration | debug on, verbose errors, default credentials, permissive headers or buckets, XXE-enabled parsers | 16, 611, 1188 |
| A03 Software Supply Chain Failures | new or unpinned dependency, install scripts, CI pulling unpinned actions, no lockfile | 1104, 829, 1357 |
| A04 Cryptographic Failures | MD5/SHA-1 for passwords or signatures, ECB, static IV, home-made crypto, `Math.random` tokens, TLS verification off | 327, 328, 330, 295 |
| A05 Injection | SQL, shell, HTML, template, LDAP, NoSQL operators from JSON (`{"$ne": null}`), header injection | 89, 78, 79, 94, 943 |
| A06 Insecure Design | business logic abuse: negative quantities, coupon reuse, race on balance, workflow steps skippable | 840, 362 |
| A07 Authentication Failures | see [authn and authz](authn-authz.md) | 287, 384, 916, 307 |
| A08 Software or Data Integrity Failures | unsigned webhooks, unsafe deserialization, auto-update without signature | 345, 502 |
| A09 Security Logging and Alerting Failures | secrets or tokens logged, security events not logged where the diff adds auth | 532, 778 |
| A10 Mishandling of Exceptional Conditions | fail-open `catch`, error paths that skip the check, stack traces to the client | 636, 209, 755 |

## 3. ASVS 5.0 chapters, by question

V1 Encoding and Sanitization (output encoding, injection), V2 Validation and Business Logic, V3 Web
Frontend Security (CSP, cookies, CORS, clickjacking), V4 API and Web Service, V5 File Handling, V6
Authentication, V7 Session Management, V8 Authorization, V9 Self-contained Tokens (JWT), V10 OAuth and
OIDC, V11 Cryptography, V12 Secure Communication, V13 Configuration, V14 Data Protection, V15 Secure
Coding and Architecture, V16 Security Logging and Error Handling, V17 WebRTC. Level 1 is the floor for
any internet-facing app; level 2 for apps holding personal or financial data.

## 4. Input validation at every boundary

- Validate on the server with a schema (zod, valibot, pydantic, serde with `deny_unknown_fields`) at each
  entry: route handler, server action, webhook, queue consumer, CLI, file parser. Client validation is UX.
- Allowlist shapes and ranges (type, length, enum, format), reject the rest; do not try to strip
  "dangerous characters".
- Validation is not output encoding: a validated string still gets escaped for HTML and bound for SQL.
- Mass assignment: build the update object from the fields you allow, never spread the request body into
  an ORM call (`prisma.user.update({ data: req.body })` sets `role`).

## 5. SSRF (CWE-918)

Any fetch to a URL that input controls (webhooks to user URLs, link previews, image import, PDF
renderers): allowlist schemes and hosts; resolve DNS and refuse private, loopback, link-local and
metadata ranges (`169.254.169.254`, `fd00::/8`), then connect to the resolved IP; disable redirects or
re-check each hop; set a timeout and a size cap.

## 6. File uploads (ASVS V5)

Size limit before reading; type checked by content (magic bytes), not by the extension or the
`Content-Type` header; stored outside the web root or in object storage with random names; served with
`Content-Disposition: attachment` and the right type; images re-encoded; archives checked for path
traversal (zip slip) and bombs; SVG and HTML treated as active content.

## 7. Cryptography (ASVS V11)

Use the platform's vetted primitives: AES-GCM or ChaCha20-Poly1305, Ed25519 or ECDSA P-256, HMAC-SHA-256,
Argon2id for passwords (see authn), a CSPRNG (`crypto.randomBytes`, `crypto.randomUUID`, `secrets`,
`OsRng`). Compare secrets in constant time (`crypto.timingSafeEqual`, `hmac.compare_digest`, `subtle`).
TLS verification stays on (`rejectUnauthorized: false`, `verify=False`, `danger_accept_invalid_certs` are
findings outside tests).

## 8. Configuration and errors

Insecure defaults fail at startup: a required secret missing stops the process with a clear error,
instead of running with an empty key. Errors returned to clients are generic with a correlation id;
details go to logs, without secrets or tokens. `catch` blocks around a security check deny on error.

## 9. Always-on rules (codeguard style)

Rules worth checking on every diff because agents break them often: no hard-coded credentials; no
MD5, SHA-1, DES, RC4 or ECB for security; no disabled certificate validation; no `eval` on input; no
string-built queries; no secrets in URLs (they land in logs and `Referer`).
