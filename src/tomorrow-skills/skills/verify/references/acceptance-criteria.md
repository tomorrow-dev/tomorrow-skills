# Acceptance criteria to evidence

Read when the task came with criteria (a ticket, a plan task, a spec, a user's list) or when you are
about to say "requirements met".

Sources: obra/superpowers `verification-before-completion` and `requesting-code-review` (requirements
checked line by line against the plan, 2025-12), Anthropic "Best practices for Claude Code" (verify
against the stated goal, re-read 2026-12), addyosmani agent-skills (done lines tied to commands, untested
items marked manual, 2025-12), Gherkin and EARS for testable criteria (cucumber.io, 2025).

## Why

Green tests prove the tests. They say nothing about a criterion no test covers, and agents tend to declare
the task met once the suite is green. Mapping each criterion to its own evidence finds the one that was
quietly dropped.

## Method

1. **List the criteria** from the source of the task: the ticket, the plan task written by `plan`, the
   spec, or the user's message. Add the implicit ones the user stated in passing ("and keep the old
   endpoint working").
2. **For each, name the evidence** that would convince a sceptical reviewer: a named test, a command and
   its output, a response, a screenshot.
3. **Produce it** after the last edit.
4. **Mark each line** proved, failed, or not verified with the reason. "Not verified" is an honest
   result; a silent gap is not.
5. **Look for extras**: changes nobody asked for are reported, not hidden. They may need their own check.

## Shape

Free form is fine; a list works well:

```
- Returns 429 after 100 requests a minute: test `rate_limit_returns_429` (seen red, now green)
- Header Retry-After is set: curl -i output shows `Retry-After: 60`
- Limit configurable by env: not verified, no test covers RATE_LIMIT_MAX
```

## Edge cases

- **No criteria given**: restate what you understood as done in one line, and verify that.
- **Vague criterion** ("fast", "clean"): turn it into something checkable or say it cannot be verified.
- **Criterion contradicts the code's other constraints**: report the conflict; do not mark it proved.
- **Criteria changed during the work**: verify against the latest, say which version.
