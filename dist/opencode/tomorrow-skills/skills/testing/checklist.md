# Done: testing

- [ ] Every behaviour change and bug fix in the diff comes with a test in the diff: `git diff --stat <base>` lists a test file next to each changed source file, or the reason is stated; manual judgment per file.
- [ ] Each new test was seen failing for the expected reason before it passed (or, written late, after breaking the code on purpose): manual, quote the red run.
- [ ] The full suite ran after the last edit and exits 0, with skipped, todo and flaky counts read: the project's check, or the full-suite command from `scripts/detect-test-runner.sh`.
- [ ] Every failure in the run is named, with its cause or "unverified": manual.
- [ ] No focused test, reason-less skip, hard wait, non-retrying assertion, own-module mock or tautology: `scripts/lint-test-smells.sh $(git diff --name-only <base> | grep -E '\.(test|spec)\.|_test\.|(^|/)(tests?|e2e|__tests__)/')` exits 0.
- [ ] No `expect(await` on a one-shot locator query in end-to-end tests: covered by the line above (`non-retrying-assert`).
- [ ] No retry count raised, timeout lengthened or test skipped to make a failure pass: `git diff <base> | grep -nE '^\+.*(retries|retryTimes|timeout|\.skip\(|\.fixme\(|#\[ignore)'` reviewed; each hit has a ticket.
- [ ] Every new serializer, parser or encode/decode pair has a round-trip property: manual, `grep -rnE 'fc\.property|@given|proptest!'` on the changed tests.
- [ ] Critical logic changed (money, auth, permissions, parsing): `scripts/mutate-diff.sh <base>` exits 0, or exits 3 with the reason stated.
- [ ] A changed RLS policy has a pgTAP test as the owner, another user and `anon`: `supabase test db` exits 0; manual check that the policy's table appears in `supabase/tests/`.
- [ ] A changed Stripe webhook handler has a signed-payload test, a bad-signature test and a replay test: `grep -rn generateTestHeaderString` on the tests; manual.
- [ ] The instruction file names the command to run one test file: `grep -nE 'test' AGENTS.md CLAUDE.md` shows it; manual.
