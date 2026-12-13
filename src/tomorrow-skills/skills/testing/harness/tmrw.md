## In Tomorrow Code

- **Ticket criteria.** A ticket's acceptance criteria are the test list: one test per criterion, seen
  red then green, and the ticket's result cites the red and the green run. A question about a missing
  seam or an ambiguous criterion goes to the ticket and never blocks the session.
- **Verify tool.** When Tomorrow Code declares its Verify tool, it runs the full suite: run it after the
  last edit and quote its result. `.tomorrow-skills/check` is the project check otherwise, and
  `scripts/detect-test-runner.sh` only fills in when neither exists.
- **Workers.** A worker that reports "tests pass" is a subagent report: check its worktree with the
  `verify` skill's `scripts/diff-after-agent.sh`, and that its diff contains the tests.
- **Review.** The Review tool's fresh context reads the tests first: a test changed to match the code,
  or a mock of the project's own module, is a finding.
