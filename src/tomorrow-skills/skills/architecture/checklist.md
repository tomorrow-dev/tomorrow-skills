# Done: architecture

- [ ] Every costly-to-reverse choice in the change has an ADR, new or linked: `git diff --name-only <base> | grep -E '(package\.json|Cargo\.toml|pyproject\.toml|go\.mod|migrations/|openapi|swagger|\.proto$)'` lists files, and `git diff --name-only <base> -- docs/adr docs/decisions` (the project's ADR folder) is not empty, or the description links an existing ADR; manual judgment on what is costly.
- [ ] ADRs are sound: `scripts/adr-lint.sh` exits 0 (names, no duplicate number, known status, at least two alternatives, a negative consequence, superseded links).
- [ ] No accepted ADR rewritten: `scripts/adr-lint.sh --base <base>` exits 0.
- [ ] Each ADR's alternatives are real (no straw man) and its decision reads to a non-developer: manual.
- [ ] A new runtime dependency was scored against the dependencies table (maintenance, security, size, licence, lock-in): manual, the ADR or commit message names the rival.
- [ ] No interface, trait or abstract class with a single implementation unless it sits at an external boundary: manual, `grep -rnE '^(export )?(interface|abstract class) |^pub trait ' <changed files>` and count implementations.
- [ ] The OpenAPI document changed with the handlers and lints clean: `scripts/api-lint.sh` exits 0, or exits 3 and the answer says the API is unchecked.
- [ ] No breaking API change in a minor version: `scripts/api-lint.sh --base <base>` runs `oasdiff breaking` and exits 0, or the change ships as a new major version with an ADR.
- [ ] Error responses are `application/problem+json` with no stack trace: covered by `api-lint.sh` (`error-response-problem-json`, `no-stack-trace-field`); for code without a spec, `git diff <base> | grep -nE '^\+.*(err(or)?\.stack|stack_?trace|traceback)'` reviewed.
- [ ] Every new collection endpoint paginates by cursor with a maximum limit: manual.
- [ ] New tables: invariants as constraints, `timestamptz`, no float money, one owning module: `git diff <base> -- '*.sql' | grep -nE '^\+.*\b(timestamp( |,|$)|float|real|double precision|serial)\b'` prints nothing, or each hit is justified.
- [ ] Next.js projects: only the DAL imports the database client: the `grep` of `stack-nextjs.md` (Architecture, The DAL) prints nothing; the DAL files start with `import 'server-only'`.
- [ ] Supabase projects: internal tables and `security definer` functions are in a non-exposed schema: `git diff <base> -- supabase/migrations | grep -nE '^\+.*security definer'` hits are all in `private.`; manual.
- [ ] Rust library crates: `cargo semver-checks` exits 0 when the public API changed (run where heavy builds run).
