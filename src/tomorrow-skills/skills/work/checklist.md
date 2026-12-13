# Done: work

- [ ] Every file in the diff traces back to the request: `git diff --stat` (plus `git status --short` for new files) lists nothing unexpected; manual judgment per file.
- [ ] Every file dirty at the start is untouched: `scripts/dirty-baseline.sh check` exits 0.
- [ ] No discarding git command ran without consent: `grep -nE 'reset --hard|checkout --|clean -f|push (-f|--force)|stash drop|branch -D'` over the session's commands finds nothing unapproved; manual.
- [ ] No one-step plan and no plan for trivial work: manual.
- [ ] Each subagent's result is backed by a diff in scope: `../verify/scripts/diff-after-agent.sh <base> <paths>` (the `verify` skill's script) exits 0.
- [ ] Each delegation prompt names goal, scope, constraints and return format, and matches one of the four reasons: manual.
- [ ] No new config file, README or single-implementation abstraction nobody asked for: `git diff --name-status --diff-filter=A` reviewed; manual.
- [ ] Every question asked was a stop case or an open product decision, with a recommended answer: manual.
- [ ] The project's verification ran after the last edit and passed: see `verify`.
