# Choosing a dependency

Read when adding a runtime dependency, choosing between libraries, frameworks or managed services, or when
someone proposes "just use X".

Sources: OpenSSF Scorecard <https://scorecard.dev> (v5, read 2026-12); OpenSSF "Concise Guide for
Evaluating Open Source Software" (2023, read 2026-12); deps.dev <https://deps.dev>; Russ Cox, "Our Software
Dependency Problem" (2019); research `skills-veille-2026-12.md` §4.3 (a new dependency without an ADR is
flagged in review). Supply-chain controls (lockfiles, audit, pinning, provenance) belong to `security`.

## 1. The question first

A dependency is code you did not write, will not review in full, and must upgrade forever. Before
comparing libraries, ask whether you need one:

- Is it already in the tree (a transitive dependency, the platform, the standard library)?
- Would twenty lines of your own code do, tested, with no upgrade treadmill? (Date math, crypto, parsers
  for real formats and protocols: no. A `chunk` or `debounce`: yes.)

## 2. Criteria

Score each candidate, "write it ourselves" included when credible:

| Criterion | Look at | Bar |
|---|---|---|
| Fit | Does it solve this problem, not a bigger one? | Uses most of what it brings |
| Maintenance | Last release, open issues trend, maintainers (bus factor) | A release within a year, more than one maintainer for anything central |
| Security | OpenSSF Scorecard, advisory history, response time | No unpatched critical advisory; Scorecard read |
| Size | Install and bundle size, transitive count (`npm ls --all`, `cargo tree`) | Proportionate to the job; client bundle measured |
| License | SPDX identifier | Compatible with the project's licence and distribution |
| API stability | Semver respected, changelog, deprecation policy | Breaking changes announced, migration notes |
| Lock-in | What leaves with it: data formats, hosting, proprietary APIs | An exit path you could describe in a paragraph |
| Ecosystem | Types shipped, docs, the team's experience | Types for TS; documentation for the version you install |

## 3. Decide and record

- Costly to reverse (a framework, an ORM, an auth provider, a state library, a managed datastore, any
  SDK whose types spread through the code): an ADR with the scored candidates ([adr](adr.md)).
- Cheap to reverse (a leaf utility used in one module): the commit message names the alternatives.
- Contain it: wrap a vendor SDK behind a module you own when its types would otherwise spread; that wrapper
  is a justified interface (an external boundary, see [modules](modules.md)).
- Pin the version range per the project's policy, commit the lockfile, and let `security` run the audit.

## 4. Managed services

Same table, plus: pricing at ten times today's usage, the data export path, the region and data residency,
the SLA versus your own SLO, and what the app does when the service is down. A managed service is a
dependency you cannot patch.

## 5. Red flags

- Added for one function of a large library.
- Last release years ago, a single maintainer, for something on the request path.
- A licence nobody read.
- A client-side dependency added without measuring the bundle.
- Two libraries for the same job in one codebase (two date libraries, two HTTP clients): pick one in an
  ADR and plan the migration.
