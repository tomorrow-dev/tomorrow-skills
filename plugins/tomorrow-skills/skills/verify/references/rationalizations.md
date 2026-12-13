# Red flags and rationalisations

Read when you feel the pull to claim success without running anything, or when someone pushes you to.

Sources: obra/superpowers `verification-before-completion` (red flags, rationalisation table, 2025-12),
trailofbits skills (rationalisations to reject, 2025-12), Anthropic "Best practices for Claude Code"
(re-read 2026-12), Tomorrow Skills iron law 2.

## Red flags

Words that come before evidence. When one appears in your draft and no command ran since the last edit,
stop and run it.

- "should work", "should pass", "ought to be fine"
- "looks good", "looks correct", "seems right"
- "probably", "most likely", "I'm confident"
- "Done!", "Fixed!", "All set", "Great, that works" with no output quoted
- "the tests passed earlier"
- "the agent said it's done"
- about to commit, push or open a pull request without a run after the last edit
- relieved to be finished, tired, or rushing

## Rationalisations

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "It's a one-line change, obviously fine." | One-liners break builds: a typo, an import, a wrong type. | Run the check; it takes less time than the retraction. |
| "I'm confident." | Confidence is not evidence. | Show the output. |
| "The tests passed a minute ago." | Before the last edit. That code is gone. | Run again. |
| "The type checker is green." | It does not run the behaviour. | Run the tests or exercise the feature. |
| "The subagent reported success." | A report is a claim from the process that may have failed. | Run `diff-after-agent.sh`, read the diff, run the checks. |
| "The suite is green, so the requirements are met." | Tests cover what someone wrote tests for. | Map each criterion to evidence. |
| "The user is in a hurry, they said skip it." | A wrong "done" costs them more than the minutes. | Run the fastest real check and say what was skipped. |
| "CI will catch it." | Then you are claiming something you have not seen. | Say "not verified locally, waiting on CI". |
| "Only a doc or config change." | Configs break deploys; docs ship broken links. | Run the check that covers it, or say none does. |
| "The check is flaky, the failure is unrelated." | Unproved. | Show it fails the same way on the base commit. |
| "There is no check, so I can't verify." | You can still exercise it and propose one. | Say so, show what you exercised, propose the smallest check. |
| "Just this once." | That is every time. | Run it. |

## Under pressure

When the user asks you to skip the check or to say it passes: do not write that it passes. Offer the
fastest honest path (the narrowest check that covers the change), run it, and state what remains
unverified. Their call to ship unverified is theirs to make knowingly.
