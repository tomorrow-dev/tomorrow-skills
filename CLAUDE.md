# Tomorrow Skills

v2 is being rebuilt: framing and plan in `docs/internal/adr/0035-*.md` and `0036-*.md`, work in `docs/backlog.md`
(top section; `tomorrow-skills ticket` reads it there). Named senior-mode until 2.0.0 (ADR 0037): the old name stays
only in history and in `migrate`. v1 lives at the tag `senior-mode--v0.9.0`; ADR 0001-0034 and
`docs/internal/specs/` are its history.
Docs: the public ones are English, in `README.md` and `docs/`, every claim checked in the code. The maintainers'
notes (ADRs, specs, vision, skill style) live in `docs/internal/`; a new ADR goes to `docs/internal/adr/`.

## Commands

- Verify everything: `bin/tomorrow-skills check` (runs `.tomorrow-skills/check`: ShellCheck, build drift, `tests/test-*.sh`).
- After any change under `src/` or `bin/`: `bin/tomorrow-skills build`, and commit the generated files with it.
- One test: `tests/test-<name>.sh`.
- No GitHub CI (Actions is locked on the account): a green local `check` is the merge guard.

## Code map

- `bin/tomorrow-skills`: the entry point: usage, `source` lines, command dispatch. Nothing else.
- `bin/lib/<domain>.sh`: definitions only (functions, constants). `common.sh`: `VERSION`, `die`,
  `repo_root`. `check.sh`: `check` (the project's checks: `.tomorrow-skills/check`, else detection).
  `guard.sh`: the non-negotiable guards (`setup` git hooks, `hook`, `guard bash` for harness hooks, the
  secret scan with `secret-patterns`). `tracker.sh`: `ticket` (backlog file or GitHub
  Project, one tool-neutral view). `review.sh`: `review` (an agent in a fresh headless session: claude,
  opencode or codex). `security.sh`: `audit` (dependency auditors), `protected` (`.tomorrow-skills/protected`).
  `devops.sh`: `devops plan|apply` (CI, CODEOWNERS, release-please, ruleset). `legacy.sh`: `hotspots`, `ratchet`.
  `ui.sh`: `shots` (Playwright CLI). `org.sh`: `org` (the repositories of `.tomorrow-skills/product`).
  `migrate.sh`: `migrate` (a repository set up under senior-mode), `migrate_needed` (refuses the old folder).
  `build.sh`: `build` (src/ to every harness package, `--check` for drift). `docs.sh`: the generated
  `docs/reference/` (skills, agents, CLI), written by `build`. `install.sh`: `install`
  (symlinks of `dist/` into opencode or Codex).
- `src/<plugin>/` (style: `docs/internal/skill-writing.md`): the one source: `plugin.json`, `skills/<name>/SKILL.md` (frontmatter `invocation: auto|explicit`),
  `agents/<name>.md` (frontmatter `access: read|write`), `hooks/hooks.json` (Claude Code, tmrw),
  `opencode/<name>.ts` (opencode plugins).
- Generated, never edited by hand: `plugins/` and `.claude-plugin/marketplace.json` (Claude Code, also read by
  tmrw), `dist/opencode/`, `dist/codex/`, `docs/reference/`.
- `tests/lib.sh`: `sandbox` (a throwaway git repository), `expect`, `contains`.

## Pitfalls

- A module cannot rely on `BASH_SOURCE`: use `$SELF` (the entry's real path) and `$LIB`.
- A new module needs a `# shellcheck source=lib/<name>.sh` line and its `.` line in the entry point.
- `.shellcheckrc` resolves `source=` paths from the script's directory.
- `VERSION` in `common.sh` is bumped by release-please, with the generated manifests it lists: never by hand.
- The core plugin ships a copy of `bin/`: a change to `bin/` is drift until `build` runs.
