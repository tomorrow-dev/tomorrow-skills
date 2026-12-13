# Rationalisations

Read when you, the user or a reviewer reach for one of the excuses below, or under time pressure on a cleanup or a
review.

Sources: superpowers rationalisation tables (obra/superpowers, MIT, re-read 2026-12); Feathers, *Working
Effectively with Legacy Code* (2004), chapter 6; Google Engineering Practices, "The Standard of Code Review" and
"Handling pushback" (re-read 2026-12); Fowler, *Refactoring* 2nd ed. (2018), chapter 2.

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "It's just a refactor, no need to run the tests." | A refactoring is defined by unchanged behaviour; only the tests say it is unchanged. | Run them after each step. |
| "There are no tests, so I'll be careful." | Care does not detect a changed output; a test does. | Characterization tests first, then the change (legacy-seams.md). |
| "Writing tests for this legacy code takes too long." | Sprout or wrap takes minutes and keeps the new code tested. | Sprout method or class; characterize the host later. |
| "Let's rewrite it from scratch, it'll be faster." | The old code holds fixes and edge cases nobody wrote down; rewrites run late and regress. | Characterize, then replace piece by piece (strangler fig). |
| "I'll fix the behaviour while I'm refactoring." | A reviewer can no longer see which line was meant to change the result. | Refactor commit, then a separate `fix:` commit. |
| "I'll clean it up later." | Later rarely comes, and the next change pays for the mess. | Tidy what this change touches now; ticket the rest. |
| "While I'm here, I'll clean up this other module too." | The diff grows, the review weakens, and unrelated code breaks. | Only what the change touches; the rest is a ticket. |
| "Let me add an abstraction in case we need it." | Speculative generality: cost now, maybe never used, often wrong. | Extract at the third occurrence. |
| "LGTM" (after reading the description) | Nobody read the code; the bugs ride through. | Read every line you approve, or say what you skimmed. |
| "I reviewed my own diff, it's fine." | Same context, same blind spots; it is a re-read. | A fresh-context reviewer: subagent, harness review or `tomorrow-skills review`. |
| "I'll block until they use my preferred style." | Style the linter does not enforce is the author's choice; blocking slows the team. | `nitpick:` non-blocking, and propose a lint rule. |
| "The reviewer said so, I'll just apply it." | Reviewers are wrong too; blind fixes introduce bugs. | Check the finding against the code, then fix or answer with evidence. |
| "The pull request is big but it's all related." | Review quality drops past a few hundred lines. | Split: structure first, stacked, flagged or by layer (change-size.md). |
| "It's only 2,000 lines because of the lock file." | Then the script will say so. | `scripts/diff-size.sh` excludes generated files; look at what remains. |

## Pressure phrases

When the request says "quickly", "just", "no time", "skip the tests", "approve it, it's fine", the method does not
change; the steps get smaller. Say in one line what you are skipping and the risk, or do the small safe version
(sprout instead of a refactoring, a size warning instead of a full review).
