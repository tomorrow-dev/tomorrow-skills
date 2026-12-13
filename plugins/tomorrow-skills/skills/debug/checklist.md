# Done: debug

- [ ] The cause is stated with its origin (file and line) and the evidence that confirmed it: manual, in the report.
- [ ] The bug reproduces on demand, as a test or one command: manual, the command is quoted.
- [ ] The regression test fails without the fix: `git stash push -- <fixed source files> && <test command>` exits non-zero, then `git stash pop`.
- [ ] The regression test passes with the fix, and the full suite passes: the project's verification exits 0 (`verify`).
- [ ] When a good version was known, the first bad commit was found: `scripts/bisect-run.sh <good> -- <command>` exits 0.
- [ ] An order-dependent failure names its polluter and the polluter is fixed: `scripts/find-polluter.sh ...` exits 0 before the fix and 1 after.
- [ ] No wait on time added to tests: `git diff <base> | grep -nE '^\+.*(waitForTimeout|sleep\(|time\.sleep|thread::sleep|setTimeout\(r)'` prints nothing.
- [ ] No test skipped, focused or retried as the fix: `git diff <base> | grep -nE '^\+.*(\.skip\(|\bxit\(|\.only\(|@Ignore|#\[ignore\]|mark\.skip|retries:)'` prints nothing.
- [ ] No debug instrumentation left: `git diff <base> | grep -nE '^\+.*(console\.(log|debug)|debugger;|dbg!\(|breakpoint\(\)|pdb\.set_trace|DEBUG-)'` prints nothing.
- [ ] No swallowed error added: `git diff <base> | grep -nE '^\+.*catch *(\([^)]*\))? *\{ *\}'` prints nothing.
- [ ] At most three fixes tried before stepping back; a design cause is a proposal or a ticket: manual.
