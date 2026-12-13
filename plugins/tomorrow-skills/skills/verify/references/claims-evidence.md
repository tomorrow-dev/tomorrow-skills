# Claims and the evidence each needs

Read when you are about to state that something works, passes, is fixed or is done, and are not sure what
proves it.

Sources: obra/superpowers `verification-before-completion` (identify, run, read, verify, then claim;
2025-12), Anthropic "Best practices for Claude Code" (give the agent a way to verify its work,
code.claude.com/docs/en/best-practices, re-read 2026-12), OpenAI Codex agent prompt (run the tests and
the build before yielding, 2025-11), aider usage tips (paste raw errors, re-run after each change,
2025-12), Tomorrow Skills ADR 0035 and 0038.

## Contents

1. The gate
2. Claim to evidence table
3. Freshness
4. Reading the output
5. Saying it

## 1. The gate

Before any sentence that implies success:

1. **Identify** the command whose output would prove the claim.
2. **Run** it in full, after the last edit, not a subset you picked to be fast.
3. **Read** the exit code and the whole summary, including skipped and warning counts.
4. **Compare** the output with the claim. If they differ, the claim changes, not the reading.
5. **Claim** only what the output shows, and cite it.

Skipping a step is not a smaller version of verification; it is a guess.

## 2. Claim to evidence table

| Claim | Evidence that proves it | Not enough |
|---|---|---|
| "Tests pass" | The full suite's run after the last edit, exit 0, 0 failed | One test file; a run before the edit; "tests should pass" |
| "Build succeeds" | The build command, exit 0 | Lint or type check green |
| "Lint is clean" | The linter's run, exit 0, no new warnings | The build passing |
| "Bug fixed" | A test reproducing the original symptom, seen failing before, passing now | The code changed; the error message went away once |
| "Regression test added" | The test fails with the fix reverted and passes with it | The test passes |
| "Feature works" | The behaviour exercised: command output, HTTP response, screenshot | The unit tests of its parts |
| "Requirements met" | Each acceptance criterion mapped to its evidence ([acceptance criteria](acceptance-criteria.md)) | Green tests |
| "Agent completed" | The diff checked, then the checks run by you ([subagent reports](subagent-reports.md)) | The agent's report |
| "Migration is safe" | Applied and rolled back on a copy, or the project's migration linter | Read through it |
| "Performance improved" | Before and after numbers, same environment | "It feels faster" |
| "Works on CI" | The CI run of this exact commit, green | Green locally |
| "No secret committed" | The secret scan or hook ran on the diff | Nothing looked like a key |

## 3. Freshness

Evidence expires on the next edit, including formatting, a rename, a rebase or a merge. If anything
changed since the run, run again. A cached or incremental run is fine when the tool guarantees
invalidation; a run you remember is not.

## 4. Reading the output

- The exit code first: some runners print "PASS" lines before failing at teardown.
- Skipped, pending, `xfail`, `.only` and `--passWithNoTests` turn red into silence. A suite that ran 0
  tests passes.
- Warnings that are new since your change are findings, not noise.
- The first error, not the last line: later errors are often consequences.
- Paste the raw failing lines when you report a failure; paraphrase loses the clue.

## 5. Saying it

One or two sentences: what ran, what it showed, what was not verified. For example: "`npm test` and
`npm run build` exit 0 after the last edit (212 passed, 0 skipped); the email sending is not verified, no
SMTP in this environment." Never "should be fine", never "done" alone.
