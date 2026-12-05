---
id: 0037
title: senior-mode becomes Tomorrow Skills, in the tomorrow-dev organization
status: accepted
supersedes: none (renames what ADR 0035 and 0036 describe; their decisions stand)
---

## Context

Since ADR 0035 this repository is the rigor half of a pair: Tomorrow Code (`tmrw`) runs the agents, this
repository says how a change is framed, proven and shipped. The two share the `tomorrow.*` fields but not a
name, and nothing in "senior-mode" says it belongs with Tomorrow Code. Both projects move to one GitHub
organization, `tomorrow-dev`.

## Decision (owner, 2026-12-05)

1. **Names.** The project is **Tomorrow Skills** in prose and `tomorrow-skills` as an identifier. The
   marketplace and the core plugin are `tomorrow-skills`; the modules are `tomorrow-security`,
   `tomorrow-devops`, `tomorrow-legacy`, `tomorrow-ui` and `tomorrow-org`. The CLI is `tomorrow-skills`,
   the project folder `.tomorrow-skills/`, the git hook marker `# tomorrow-skills hook`, the secret marker
   `tomorrow-skills: allow-secret`, the CI workflow and ruleset of `devops` `tomorrow-skills`.
2. **Repository.** `tomorrow-dev/tomorrow-skills` (`https://github.com/tomorrow-dev/tomorrow-skills`), the
   sister of `tomorrow-dev/tomorrow-code`. The maintainer transfers it; GitHub redirects the old URL.
3. **No alias** (implementation choice, to confirm). The old names do not keep working: no `senior-mode`
   command, no plugin under the old name. A clean break costs one migration per user, and leaves one name
   to search for.
4. **Migration in the CLI** (implementation choice). `tomorrow-skills migrate` renames `.senior-mode/` to
   `.tomorrow-skills/` (`git mv` when tracked), writes the git hooks of the old `setup` again, and renames
   the allow-secret markers; it names the old CI workflow, which `devops apply` replaces. The commands
   that read the folder (`check`, `ticket`, `devops`, `ratchet`, `org`, `protected`) refuse to run while
   only `.senior-mode/` exists: its checks and protected zones would be silently ignored.
5. **Version.** A breaking change: release-please cuts 2.0.0 from a `!` commit. Tags become
   `tomorrow-skills--v<version>`; `bootstrap-sha` bounds the first changelog at the 1.4.0 release, whose
   tag keeps its old name. Earlier tags, `senior-mode--v0.9.0` (v1) included, keep theirs.
6. **English only.** `README.fr.md` leaves: one README to keep true.

## Consequences

- Users uninstall the `senior-*` plugins and the `senior-mode` marketplace, install the new ones, and run
  `tomorrow-skills migrate` in each repository (the README says how).
- The CHANGELOG entries up to 1.4.0, ADR 0001-0036, `docs/specs/` and the v1 part of `docs/backlog.md`
  keep the old name: they describe the past.
- The `senior-mode-sandbox` repository keeps its name until it is reset (backlog, phase 0).
