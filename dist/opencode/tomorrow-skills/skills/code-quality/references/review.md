# Reviewing a change, and receiving a review

Read when asked to review a pull request or a diff, when briefing someone who will merge, or when review
feedback arrives on your own change.

Sources: Google Engineering Practices, "The Standard of Code Review", "What to look for in a code review",
"Navigating a CL in review", "Speed of Code Reviews", "Handling pushback", and the author's guide "How to handle
reviewer comments" <https://google.github.io/eng-practices/review/> (re-read 2026-12); superpowers
`requesting-code-review` and `receiving-code-review` (obra/superpowers, MIT, re-read 2026-12): the reviewer
prompt kept in its own file, verify before implementing, no performative agreement; ADR 0035 (fresh-context
review); the `reviewer` agent of this plugin (`agents/reviewer.md`).

## 1. The standard

Approve a change once it definitely improves the overall code health of the system, even if it is not perfect.
There is no perfect code, only better code. A reviewer who blocks on polish slows every change and teaches
authors to send bigger, rarer ones; a reviewer who waves through changes that make health worse lets the codebase
decay one "small exception" at a time.

Principles that settle arguments (Google):

- Technical facts and data overrule opinions and personal preference.
- The style guide is the authority on style; anything it does not cover is the author's choice, unless it hurts
  consistency with the surrounding code. Style the tools enforce is never discussed by hand.
- Design is not style: it is weighed on principles, not taste.
- When no rule applies, ask for consistency with the codebase, as long as that does not worsen health.

## 2. Independence

The author, and the context that wrote the code, read what they meant, not what was written. So:

- The review runs in a **fresh context** that saw only the diff, the spec and the standards: the harness's own
  cold review when it has one; else a subagent in a fresh context (the `reviewer` agent, read-only, whose prompt
  lives in its own file); else `tomorrow-skills review <base> [--harness h] [--agent reviewer]`, the same
  instructions in a new headless session.
- Give it the base, the spec or ticket, and the standards files, never your opinion of the change.
- A self-review in the same context is still worth doing (read your own diff before asking anyone), but it is a
  re-read and is never called independent.

## 3. Preparing the review

1. Base: what the user names, else `git merge-base origin/HEAD HEAD` (or `main`). `git diff <base>...HEAD` must
   not be empty.
2. Size: `scripts/diff-size.sh <base>`. Over the limit, say so first: the review will be weaker, and splitting
   (change-size.md) may be the first finding.
3. Spec: the ticket or spec named in the branch or commits, the acceptance criteria, the ADRs whose paths the diff
   touches. No spec: review against the ticket's expected behaviour, and say there was none.
4. Standards: instruction files (`AGENTS.md` or the equivalent), `CONTRIBUTING.md`, lint and format configs, coding
   standards documents.
5. Run the project's checks (`verify`): a review of a change that does not build is wasted.

## 4. What to look at (in this order)

Navigate: read the description and the overall shape first; then the main file (where the core logic changes),
and send design objections now, before reading the rest; then the remaining files in a sensible order.

| Area | Questions |
|---|---|
| Design | Do the pieces belong here? Does it fit the system's architecture and ADRs? Is now the time for it? |
| Functionality | Does it do what the spec says, all of it and nothing else? Edge cases, concurrency, error paths, user-visible behaviour (look at it run for UI changes) |
| Complexity | Can a reader understand each line quickly? Over-engineering: is anything built for a need nobody has? |
| Tests | Is new behaviour tested? Would the tests fail if the code broke? Are they readable and maintainable? |
| Naming | Do names say what things are and do? |
| Comments | Do they say why, not what? Are TODOs tracked? |
| Style and consistency | Settled by the linter and the codebase; never a blocking item by hand |
| Documentation | README, API docs, changelog, env vars updated when behaviour or interfaces change |
| Every line | Read each line you were asked to review; skim generated code and data, and say you did |
| Context | Look at the whole file and the callers: is the system better or worse after this? |
| Production | Unhandled errors, injection, missing authorization at a boundary, secrets, unbounded queries or loops over I/O, a migration that cannot be rolled back |
| Good things | Say what was done well; it teaches as much as the criticism |

On a screen change, ask for the evidence the frontend work produces (screenshots at the project's widths, light
and dark, every state); on security-sensitive code, ask for a security review in its own fresh context.

## 5. What blocks, what does not

Blocks: a defect (wrong behaviour, data loss, crash), a broken acceptance criterion, new behaviour without a test,
a test that cannot fail, a contradicted spec or ADR, a security hole, a change that makes code health worse
(a design that will cost every future change).

Does not block: style the tools do not enforce, taste, an alternative that is merely different, smells in code
the change does not touch, polish. These are `nit`, `suggestion (non-blocking)` or a ticket for later.

## 6. Checking the reviewer's findings

A reviewer, human or model, can be confidently wrong. Before passing on a blocking finding, open the code at the
line it cites, run the command or test that would show the defect, and keep only what holds. Report what you
dropped and why, briefly.

## 7. Briefing the merger

In plain words, for someone who will not read the diff: what the change does, what blocks and why, what is worth
a look, how big it is, and your verdict (merge, merge after fixes, do not merge). The harness may read a fixed
first line (the `reviewer` agent starts with `VERDICT: ok` or `VERDICT: block`); otherwise the form is free.

## 8. Speed

Respond fast: within one business day at most, sooner when you are not in focused work. A slow review costs the
author more than a slightly imperfect one costs the codebase. Large change, little time: send the design comments
first and say when the rest will come. "LGTM with comments" is fine when the remaining comments are non-blocking
and you trust the author to address them.

## 9. Receiving a review

1. Read every comment before changing anything; ask about the unclear ones first.
2. For each finding, check it against the code: reproduce the defect, read the line, run the test. A finding is a
   claim, not an order.
3. Real: fix it, with a test when it is a defect. Wrong: answer with the evidence (the test that covers it, the
   line that handles it), politely and without performative agreement ("You're absolutely right!" before
   checking is the failure mode). Unsure: say what you checked and ask.
4. Prefer fixing the code over explaining in the thread: if the reviewer did not understand it, the next reader
   will not either.
5. Run the checks again (`verify`) and reply on each thread with what changed.

## Red flags

- "LGTM" on a diff nobody opened, or after reading only the description.
- A review in the same context as the code, called independent.
- Blocking on quote style, import order, or anything a formatter could fix.
- Accepting every finding without checking, or rejecting them without evidence.
- Fifty comments of equal weight: the author cannot tell which three matter.

## Checks

- The review ran in a fresh context: the report comes from the reviewer subagent, the harness's review, or
  `tomorrow-skills review`; manual.
- Every blocking finding cites a file and line, and was checked against the code: manual.
- Every comment carries a label and a blocking decoration: see review-comments.md.
