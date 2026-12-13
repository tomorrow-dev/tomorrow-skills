# Threat modeling with STRIDE

Read before building a new subsystem, service, data store, integration or trust boundary (file uploads, a
public API, SSO, a webhook consumer, an agent with tools), and when a design review asks "is this safe?".

Sources (read 2026-12-13): OWASP Threat Modeling Cheat Sheet
<https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html>; Adam Shostack's four
question framework (Threat Modeling Manifesto, <https://www.threatmodelingmanifesto.org/>); Microsoft
STRIDE categories; research `skills-veille-2026-12.md` §4.13.

## 1. Why before the code

A missing control found in design costs a paragraph; found in review it costs a rewrite; found in
production it costs an incident. A threat model is short: one page for a feature, kept next to its ADR or
spec, updated when the design changes.

## 2. The four questions

1. **What are we working on?** A data-flow sketch: actors, processes, data stores, external services,
   and the **trust boundaries** between them (browser to server, server to third party, tenant to tenant,
   model output to tools). Text is enough:
   `browser -> [boundary] -> upload API -> S3 (private) -> [boundary] -> resize worker -> CDN`.
2. **What can go wrong?** STRIDE on each element and each flow that crosses a boundary.
3. **What are we going to do about it?** A mitigation per threat, or an accepted risk with an owner and a
   reason. Each mitigation becomes a task with a test.
4. **Did we do a good enough job?** Review it with someone who did not write it; check each mitigation
   landed (tests, a grep, the checklist).

## 3. STRIDE

| Letter | Threat | Property broken | Typical mitigations |
|---|---|---|---|
| S | Spoofing an identity | Authentication | Verified sessions, signed webhooks, mTLS between services, OIDC |
| T | Tampering with data or code | Integrity | Server-side validation, signatures, parameterised queries, immutable artefacts |
| R | Repudiation | Non-repudiation | Audit log of security events with actor and time, append-only |
| I | Information disclosure | Confidentiality | Authorization per object, encryption, minimal responses, no secrets in logs |
| D | Denial of service | Availability | Size limits, timeouts, quotas, rate limits on costly paths, queues |
| E | Elevation of privilege | Authorization | Deny by default, least privilege, role checks on the server, sandboxing |

Apply it per element: external actors (S, R), processes (all six), data stores (T, I, D, plus R for
logs), flows (T, I, D).

## 4. Worked example: avatar upload with a resize worker

Design: the browser asks the API for a presigned upload URL, uploads to a private bucket, a worker resizes
and publishes to a CDN.

- **S**: who may request a presigned URL? Only the logged-in user, for their own avatar key
  (`avatars/<userId>/...` decided by the server, not the client).
- **T**: the client chooses the file content: the worker checks magic bytes, re-encodes the image, and
  rejects non-images; the presigned URL fixes content type and a size limit (`content-length-range`).
- **R**: log who uploaded what key, when.
- **I**: bucket private; the CDN serves only resized outputs; EXIF (GPS) stripped on re-encode.
- **D**: size cap, worker timeout and memory limit (decompression bombs), per-user upload quota.
- **E**: the worker runs with write access to one prefix only; the image library is patched (image
  parsers are a classic RCE surface), sandboxed if possible.

Each line becomes a task or an accepted risk. The diff review later checks they landed.

## 5. LLM features

Add to STRIDE: who controls each piece of text the model reads, what tools it can call, and where its
output goes. The lethal trifecta check lives in [LLM top 10](llm-top10.md).

## Done

Every element and boundary-crossing flow has each relevant STRIDE letter answered by a mitigation (with
its test or check) or an accepted risk (with an owner). The model sits next to the spec or ADR.
