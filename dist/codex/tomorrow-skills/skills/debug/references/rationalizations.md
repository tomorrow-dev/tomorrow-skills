# Rationalisations and red flags

Read when tempted to skip the cause, the reproduction or the regression test, or when someone asks for
"just a quick patch".

Sources: obra/superpowers `systematic-debugging` rationalisation table and red flags
(github.com/obra/superpowers, read 2026-12); the counter-example wshobson `debugging-strategies`
(generic advice without completion criteria, tessl score 52%, read 2026-12).

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "It's simple, I can see the problem." | Seeing the symptom is not knowing the cause; simple bugs have origins too. | Say where the bad value comes from before editing. |
| "Production is down, no time for process." | A guess shipped under pressure is the second incident. | Mitigate (roll back, revert, flag), then find the cause. |
| "Just wrap it in a try/catch / add `?.`." | It hides the error and passes the bad state on. | Trace the value to its origin. |
| "Let me try this first, then investigate." | The first patch sets the pattern; investigation never comes. | One written hypothesis, one check. |
| "Several changes at once saves time." | You cannot tell which one worked, and one of them breaks something. | One variable at a time; revert what did not confirm. |
| "I'll add the test after the fix works." | A test written after was never red; it may not test the bug. | Red first, or stash the fix and see red. |
| "It passed on rerun, it was flaky." | Flaky is a symptom with a cause, often a real race. | Repeat until it fails, classify, fix. |
| "Add a retry / a longer timeout / `sleep`." | It lowers the failure rate and hides the cause. | Wait on the condition; fix the race. |
| "I can't reproduce it, but it's probably X." | A fix for an unseen bug cannot be proved. | Gather evidence, instrument, reproduce. |
| "One more fix" after three. | Three failures mean the model of the system is wrong. | Stop, list facts and assumptions ([stuck](stuck.md)). |
| "Reading the history is faster than bisect." | Ten runs beat an hour of reading, and are right. | `scripts/bisect-run.sh <good> -- <cmd>`. |
| "Skip the test, the victim is fine alone." | The polluter is still there for the next test. | `scripts/find-polluter.sh`. |

## Red flags in the output

- "Should fix it", "probably", "might be" in the report of a fix.
- A fix with no sentence of cause.
- `.skip`, `retries`, `sleep`, `waitForTimeout`, an empty `catch` or a bare `?.` in the diff.
- Debug prints left in the diff.
