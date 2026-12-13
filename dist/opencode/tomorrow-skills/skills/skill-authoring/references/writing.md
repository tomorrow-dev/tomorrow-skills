# Writing the core: rules that hold under pressure

Read when writing or rewriting the body of a skill, or when evals show the agent ignoring a rule.

Sources: obra/superpowers (iron laws, rationalisation tables, pressure tests, 2025-12), Matt Pocock's skills
(principles with their why, completion criteria), Anthropic skill-creator (explain the why instead of
shouting, 2025-12), Tomorrow Skills `skill-writing.md`.

## Contents

1. Principles with their reason
2. Iron laws
3. Completion criteria
4. Rationalisation tables
5. Red flags
6. Worked examples
7. Tone

## 1. Principles with their reason

Write "Run the full suite, not the one test: a fix often breaks a neighbour" rather than "Run the full
suite". The reason lets the agent extend the rule to the case you did not foresee, and stops it from
obeying the letter while missing the point.

## 2. Iron laws

A few rules hold without exception, worded the same way everywhere they appear. Keep them to three or
fewer per skill: a skill made only of laws gives no judgment room and buries the ones that matter. The
Tomorrow Skills laws: no fix without a root cause, no "done" without proof, no secret committed.

## 3. Completion criteria

End each step on something the agent can check: "every acceptance criterion has a test seen failing",
not "understand the requirements". The more exhaustive the criterion, the more thorough the work. A step
without a criterion gets skipped when the agent is in a hurry.

## 4. Rationalisation tables

Agents talk themselves out of rules with the same few excuses. Name each excuse, why it is wrong, and what
to do instead:

| Excuse | Why it is wrong | Instead |
|---|---|---|
| "Too simple to test" | Simple code breaks too, and the test costs a minute | Write the test |
| "I'll verify at the end" | The end never comes under pressure | Verify now |
| "The user said to hurry" | Speed without proof creates rework | Do the short version of the check |

Write the table from what the baseline run actually said, not from imagination. Each row becomes a
pressure eval.

## 5. Red flags

Phrases that signal a rule is about to break: "should work", "probably fine", "I'm confident",
"let me just…". List the ones for the domain, and the action each one calls for ("stop and run the
check").

## 6. Worked examples

One short example of the right output beats a paragraph describing it. Put long examples in a reference.
Show a bad one next to the good one only when the difference is subtle.

## 7. Tone

- No capitals for emphasis outside the iron laws: when everything shouts, nothing stands out.
- Do not impose an answer template unless a program reads the output (a commit message, a JSON report).
- Address the agent directly, in the imperative, in plain sentences.
