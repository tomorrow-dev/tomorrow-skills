---
name: debug
description: Find the root cause of a bug before changing code, then fix it at its origin with a regression test seen red then green. Use on an error message or stack trace, a crash, a wrong result, a failing test, a test that fails only with the others or only sometimes, a regression ("it used to work", "broke after the upgrade"), a fix that did not hold, and on "ça marche pas", "pourquoi ça plante", "this test fails". Not for writing tests for new behaviour (testing), slowness or memory growth (perf), reviewing a diff (code-quality), production alerting or a postmortem (observe), or setting up CI.
invocation: auto
---

# Debug

**No fix without a root cause.** Reproduce, explain why it happens, then change the code.

A fix for a symptom moves the bug somewhere you are not looking, and the same cause comes back in the
next feature. Guessing feels faster, and it is, until the third guess. The pressure to "just try
something" is strongest exactly when the cause is least understood, under a deadline or an outage.

## Steps

1. **Reproduce it.** The smallest input or sequence that shows the bug every time, ideally as a failing
   test or one command. Done when you can make it happen on demand. A bug you cannot reproduce is not
   ready to be fixed: gather evidence (exact input, versions, logs, environment) instead of guessing.
2. **Read what it says.** The whole error, the first stack frame in your code, the log lines just
   before. Done when you can say which line fails and with what value.
3. **Find what changed.** When it used to work and a good commit or version is known, bisect it with
   `scripts/bisect-run.sh <good> -- <command>` rather than reading the history. Otherwise compare with
   working code: the same feature elsewhere, the previous dependency, another environment.
4. **Trace back to the origin.** The line that throws is rarely the line that is wrong. Follow the bad
   value up the call chain to where it was first created or allowed in. Done when you can point to that
   line and say why it produces the bad value.
5. **One hypothesis at a time.** Write it down ("X is null because Y returns early when Z"), predict
   what you will see, then look: a log line, a debugger, an assertion. One variable at a time; revert
   an experiment that did not confirm. Done when the evidence confirms the cause, not when it sounds right.
6. **Regression test, red then green.** A test that fails for the bug's reason without the fix, then the
   fix at the origin, then the same test green and the full suite run (`verify`). Done when you saw both
   colours. A fix whose test was never red proves nothing.
7. **Say what it was**, in two sentences: the cause, why it happened, why the fix holds. If the same
   mistake can exist elsewhere, look, and say what you found.

## Stop after three failed fixes

Three fixes that did not hold, or each fix breaking something new: stop patching. You are missing a fact
about the system, not looking at the wrong line. Undo the failed attempts, write down what you know for
certain and what you assume, question the assumptions first, and say so to the person you work for. A
design cause becomes a proposal or a ticket, never a fourth workaround. See [stuck](references/stuck.md).

## Under pressure

Production down is a reason to mitigate first (roll back, revert, flip the flag), not to ship a guess:
a `try/catch` or `?.` that hides the error is a second bug. Mitigate, then find the cause. Skipping,
retrying or lengthening a timeout on a failing test hides it; it is not a fix.

## Where to read more

| Situation | Read |
|---|---|
| Cannot reproduce, intermittent, only in one environment, huge input | [reproduce](references/reproduce.md) |
| Error far from its cause, bad value, tracing up the call chain | [root-cause tracing](references/root-cause-tracing.md) |
| A good version exists, "it used to work", a dependency upgrade broke it | [bisect](references/bisect.md) |
| Test passes alone, fails with the others; a stray file after the suite | [test pollution](references/test-pollution.md) |
| Fails sometimes, timing, `sleep` in a test, races | [flaky tests](references/flaky-tests.md) |
| Writing the regression test, proving red then green | [regression test](references/regression-test.md) |
| Cause found: make the bug impossible at every layer | [defense in depth](references/defense-in-depth.md) |
| Three failed fixes, going in circles, a design cause | [stuck](references/stuck.md) |
| Debuggers, stack traces, logging, `git log -S`, per language | [tools](references/tools.md) |
| "Just patch it", "no time", "I see the problem" | [rationalisations](references/rationalizations.md) |

Slow code and leaks go to `perf`; writing tests for new behaviour and the flaky-test policy (quarantine,
retries in CI) go to `testing`; incidents and alerts to `observe`.

Every line of [checklist.md](checklist.md) holds before the bug is called fixed. Coverage of the
domain: [coverage](references/coverage.md).
