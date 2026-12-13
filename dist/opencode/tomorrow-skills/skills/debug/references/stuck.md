# Stuck: after three failed fixes

Read after three fixes that did not hold, when each fix breaks something new, or when the explanation
keeps changing.

Sources: obra/superpowers `systematic-debugging` ("3+ fixes failed: question the architecture",
github.com/obra/superpowers, read 2026-12); Anthropic, "Claude Code best practices"
(code.claude.com/docs/en/best-practices, read 2026-12), on restarting with a clean context after
repeated corrections; Google SRE book, "Effective Troubleshooting" (read 2026-12).

## Why three

One failed fix is a wrong hypothesis. Two is bad luck or a missing fact. Three means the model of the
system you are reasoning from is wrong, and every further fix is built on it. Fixes stacked on a wrong
model also leave the code worse than the bug did.

## What to do

1. **Stop editing.** Undo the failed attempts (`git diff` shows them; `git restore -p` your own hunks).
   A stack of half-fixes hides which change did what.
2. **Write two lists**: what you know for certain (seen in output, in this session) and what you
   assume. The bug is almost always in an assumption.
3. **Test the assumptions**, cheapest first: the version actually running, the config actually loaded,
   the function actually called (a log line proves it), the data actually in the database.
4. **Re-read the path from the entry point**, not from the crash site.
5. **Change the angle**: bisect if a good version exists ([bisect](bisect.md)), reduce the reproduction
   further ([reproduce](reproduce.md)), compare with working code.
6. **Say so.** Tell the person you work for: what was tried, what each attempt showed, what you now
   suspect. That is a result, not a failure.
7. **A design cause** (each fix exposes new coupling, the fix needs a refactor) becomes a proposal or a
   ticket with the evidence, never a fourth workaround.

For an agent: when the conversation is full of failed attempts, a fresh context with a rewritten
problem statement (the two lists above) often beats a fourth attempt in the same one (the `work` hub).

## Red flags

- "One more try" after three.
- The fourth fix touches a file none of the first three did "just in case".
- Explanations that change after every run.
