---
name: plan
description: Break framed work into small vertical tasks, each ready for someone with no context - criteria, test seams, files, order - and publish them as tickets when the project tracks work. Use after frame, on "planifie", "découpe en tickets", "write the plan", "is this ready?".
disable-model-invocation: true
---

# Plan

A task is a promise someone else can keep. The reader is a fresh session that saw none of the
conversation: what it cannot find in the task, it guesses. Vertical slices (data, logic, interface and
tests together) can each be shown working; horizontal ones ("all the models first") hide integration
problems until the end.

## Under a harness that plans

When the harness declares a planner, a workflow or a ticket backlog, plan into it, in its format. A
ticket's own sheet wins over this skill.

## Steps

1. Read the spec, its ADRs and the code it touches. Look for a prefactor that makes the rest easy. Done
   when you know the order the code wants.
2. Draft the tasks. Each one:
   - is S or M and fits one fresh session;
   - names its acceptance criteria, its test seams and the files it touches;
   - lists only the tasks that truly block it;
   - has no open question and relies on no unaccepted ADR (otherwise it is not ready: say what is missing
     with a recommended answer).
   A wide mechanical change (a rename across the codebase) is one task, done first.
3. Small work (a few tasks, nothing gated): keep the plan in the session and go. Larger or gated work:
   show the list (title, size, delivers, blocked by) and let the user adjust the granularity.
4. When the project tracks work, publish in delivery order, blockers first: `tomorrow-skills ticket add
   <S|M> "<title>"`, the body (criteria, seams, blocked by, spec path) where the tracker keeps it.

Done when every acceptance criterion belongs to exactly one task. Next: `execute`.
