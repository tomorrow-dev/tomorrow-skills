# Secrets

Read when a diff adds a key, a token, a connection string or `.env` handling, when a secret leaked, and
before shipping a client bundle.

Sources (read 2026-12-13): gitleaks 8.30.1 <https://github.com/gitleaks/gitleaks> (`git`, `dir`, `stdin`
commands since 8.19); OWASP Secrets Management Cheat Sheet
<https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html>; GitHub docs, removing
sensitive data from a repository (`git filter-repo`); Next.js environment variables docs (`NEXT_PUBLIC_`
inlining, Next.js 16, 2026-12); Tomorrow Skills iron law 3 and `bin/lib/guard.sh`.

**No secret committed.** Credentials live in the environment or a secret store.

## 1. Where secrets hide

- **Code and config**: literals, test fixtures copied from production, `docker-compose.yml`, CI files,
  notebooks, `.env` committed by mistake (`.env.example` holds names and placeholders only).
- **History**: a secret removed in a later commit is still in every clone. Scan history, not just HEAD.
- **Client bundles**: anything prefixed `NEXT_PUBLIC_` (Next.js), `VITE_` (Vite), `EXPO_PUBLIC_` (Expo),
  `PUBLIC_` (SvelteKit, Astro) is inlined into JavaScript every visitor downloads. Only publishable values
  go there. Scan the build output too: `scripts/secrets-scan.sh --dir .next/static`.
- **Logs and errors**: request bodies, headers (`Authorization`), full URLs with tokens in the query
  string, exception messages that print connection strings.
- **URLs**: tokens in query strings end up in access logs, browser history and `Referer`.
- **Images and artefacts**: Docker layers (`COPY .env`, `ARG` values), source maps, uploaded build logs.

## 2. Scanning

`scripts/secrets-scan.sh` wraps gitleaks:

| Mode | Command | Scans |
|---|---|---|
| A branch | `secrets-scan.sh <base>` | commits `<base>..HEAD`, staged and unstaged changes, untracked files |
| Whole history | `secrets-scan.sh --history` | every commit of the repository |
| A folder or build | `secrets-scan.sh --dir <path>` | files on disk (`.next/static`, `dist/`) |

Exit 0 clean, 1 leaks found (redacted), 2 usage, 3 gitleaks missing (unassessed, not clean). The
pre-commit hook of `tomorrow-skills setup` also scans each commit with its own patterns; gitleaks adds
history, entropy rules and hundreds of provider formats. A false positive gets `gitleaks:allow` on the line
or an entry in `.gitleaksignore`, visible in review; for the house hook, `tomorrow-skills: allow-secret`.

## 3. A leaked secret: rotate first

Once a secret reached a remote, a fork, a CI log or a bundle, assume it is copied. Deleting the line
protects nothing. In order:

1. **Revoke or rotate** the secret at the provider (roll the Stripe key, regenerate the token, change the
   database password). This is the only step that stops an attacker.
2. **Check usage** in the provider's logs since the leak (Stripe dashboard, cloud audit logs).
3. **Move it** to the environment or a secret store; the code reads `process.env.X` and fails at startup
   when it is missing.
4. **Purge history** if the repository is public or widely shared (`git filter-repo`, then force push with
   the owner's consent, and ask the host to drop cached views). Optional for private repos once rotated.
5. **Prevent**: the scan in the pre-commit hook and in CI; `.env*` in `.gitignore`.

## 4. Storing and using secrets

- Environment variables injected by the platform, or a secret manager (Vault, cloud secret managers,
  1Password, Doppler, SOPS-encrypted files). One secret per environment; production secrets never on
  laptops when avoidable.
- Least privilege: restricted API keys (Stripe `rk_`), scoped tokens, read-only database users where
  possible.
- Load once at startup, validate presence, never log the value. Wrap in a type that redacts on print
  (Rust `secrecy`, a custom `toString`).
- CI: secrets only in protected branches and environments; not exposed to workflows triggered by forks
  (see supply chain).

## 5. Not secrets

Publishable keys (`pk_`), the Supabase anon key, public analytics ids, OAuth client ids. They may sit in
the bundle; what protects data behind them is RLS, server checks and restricted scopes.
