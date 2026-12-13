# Supply chain: dependencies, lockfiles, builds

Read when the diff adds or upgrades a dependency, touches a lockfile or manifest, adds an install script,
or changes CI permissions.

Sources (read 2026-12-13): OpenSSF Scorecard <https://github.com/ossf/scorecard> (checks: Maintained,
Pinned-Dependencies, Token-Permissions, Dangerous-Workflow, Code-Review, Signed-Releases, Vulnerabilities);
OWASP Top 10:2025 A03; SLSA v1.0 <https://slsa.dev/>; CycloneDX and SPDX SBOM formats; npm, pnpm, cargo
docs (`npm ci`, `--frozen-lockfile`, `--locked`, `ignore-scripts`), RustSec and cargo-deny; research
`skills-veille-2026-12.md` §4.13.

## 1. Measured, not guessed

Supply-chain risk is measured by a tool. Missing data means **unassessable**, never clean:

- `tomorrow-skills audit` runs the auditor of each ecosystem it finds (npm, pnpm, yarn, cargo audit,
  govulncheck, pip-audit) for high and critical advisories. A missing auditor fails the audit on
  purpose. For each vulnerable package: is it reachable from this code, and what is the smallest upgrade
  that fixes it?
- `scorecard --repo=github.com/<owner>/<repo>` (OpenSSF Scorecard, v5) scores a dependency's project
  hygiene; read Maintained, Code-Review and Vulnerabilities first.

## 2. A new dependency

Before adding one, answer in the review:

- **Need**: does the standard library or an existing dependency already do it? Twenty lines of code beat
  a package with a hundred transitive ones.
- **Identity**: exact name (typosquats: `reqeusts`, `lodash-utils`), the publisher, the repository link
  matches, downloads and age plausible. An agent-suggested package that does not exist is a
  "slopsquatting" target: confirm it on the registry.
- **Health**: last release, open security issues, maintainers, Scorecard.
- **Install-time code**: `preinstall`/`postinstall` scripts (npm), `build.rs` and proc macros (Rust),
  `setup.py` (Python) run on every developer machine and CI. Prefer packages without them; pnpm and Bun
  block them by default, npm needs `--ignore-scripts` or an allowlist.
- **Licence** compatible with the project.

## 3. Lockfiles and reproducible installs

- The lockfile is committed and reviewed: a diff that changes it without changing the manifest needs a
  reason. Look for registry URLs that changed, integrity hashes removed, git or tarball sources.
- CI installs from the lockfile only: `npm ci`, `pnpm install --frozen-lockfile`, `yarn install
  --immutable`, `cargo build --locked`, `uv sync --locked`.
- Pin exact versions for anything that runs at build time; ranges are fine for libraries published to
  others.
- Renovate or Dependabot keep upgrades small and regular (the `maintenance` hub covers the routine).

## 4. SBOM and provenance

Produce an SBOM for shipped artefacts (`cyclonedx-npm`, `cargo cyclonedx`, `syft`) so a new advisory can
be matched in minutes. Publish packages with provenance (`npm publish --provenance`, SLSA build level 2+)
and verify signatures of what you consume where the ecosystem supports it (`npm audit signatures`).

## 5. CI is part of the supply chain

What to flag in a diff to `.github/workflows/**` or equivalent (the `ci-cd` hub owns the full method and
its `actionlint`/`zizmor` script):

- third-party actions pinned by tag instead of full commit SHA;
- `permissions:` missing at top level or wider than needed (`contents: write` on a test job);
- `pull_request_target` or `workflow_run` that checks out and runs the fork's code with secrets;
- `${{ github.event.* }}` (titles, branch names, bodies) interpolated into `run:` (script injection);
- secrets echoed, or passed to steps that do not need them;
- self-hosted runners on public repositories.

## 6. Containers

Base images pinned by digest, minimal (distroless, alpine, slim), rebuilt regularly; scanned
(`trivy image`); no secrets in layers. The `infra` hub holds the Dockerfile method.
