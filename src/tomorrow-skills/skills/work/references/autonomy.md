# Autonomy: deciding alone or asking

Read when unsure whether to ask the user, during an unattended or long autonomous run, or when the plan stops
matching reality.

Sources: obra/superpowers <https://github.com/obra/superpowers> `executing-plans`, `subagent-driven-development` (stop cases, 2025-12); research
`skills-veille-2026-12.md` §2 and §4.1 (rulings log, four stop cases); Tomorrow Skills `skill-writing.md`
(proportionate gates); Anthropic, Claude Code best practices <https://code.claude.com/docs/en/best-practices> (2025-12).

## 1. Decide alone

Anything cheap to undo: naming, file placement, a library already in the project, the order of steps, an
interpretation of an ambiguous detail. State the assumption in one line and go. A question the code, the
files or the conversation can answer is not asked: look it up.

## 2. The four stop cases

Stop and ask only for:

1. **An irreversible action**: deleting data, dropping a table, a destructive git command (others-changes.md).
2. **A security-sensitive action**: credentials, permissions, auth, exposing data.
3. **A shared side effect**: push, merge, publish, deploy, sending a message, opening an issue in someone
   else's repository.
4. **A broken plan**: the task turned out different in kind or size from what was agreed.

Plus a product, design or architecture decision the code and the conversation do not settle.

## 3. How to ask

Batch every blocking question in one message, three or four at most, each with a recommended answer first and
the cost of each option. Do all the work that does not depend on the answer before asking. Under a harness
with tickets, the question goes to the ticket and the session goes on with what it can do.

## 4. Rulings log

In a long autonomous run, keep a short log of the decisions taken alone: the question, the choice, the reason.
Report it at the end so the user can overturn any of them cheaply.

## 5. Not narrating

Do not announce what you are about to do; do it, then say what changed. Progress updates are short.

## Rationalisations

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "Better ask to be safe" | Each question costs the user a context switch | Decide, state the assumption |
| "They said go, so push too" | A push is a shared side effect | Ask, unless the project's rules say otherwise |
| "I will adjust the plan quietly" | The user agreed to the old one | Stop, report, re-plan |

## Done

Every question asked falls under a stop case or an open product decision, was batched with recommendations,
and every decision taken alone is in the final message or the rulings log.
