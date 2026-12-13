---
name: frame
description: Turn an idea into settled decisions before building - size it by risk, find the facts, ask only what the user alone can decide, write the spec when it earns one. Use on "cadrons", "frame this", "je veux", "on devrait", "c'est gros ?", "pose-moi tes questions", or a request whose intent or shape is unclear.
disable-model-invocation: true
---

# Frame

A decision left open does not stay open: someone makes it silently, usually halfway through the code,
and nobody can review a choice they never saw. Framing surfaces those decisions while they are cheap,
and no more of them than the risk deserves.

## Under a harness that frames

When the harness declares its own framing or planner, or the work comes from a ticket, use that: the
ticket and the project's rules win over these steps. Questions go to the ticket, never block the session.

## Steps

1. **Size it by risk**, in one line with the criterion that decided ("M: adds a dependency"). Between two
   sizes, take the larger.
   - **S**: one module, no new dependency, no changed interface, trivially reversible. No framing: say so
     and build it.
   - **M**: a bounded feature or refactor; may add a dependency or change an internal interface.
   - **L**: a new subsystem, a data migration or model change, authentication, money, a public interface,
     anything irreversible or cross-cutting.
2. **Gather the facts**: the code, the docs (`docs/vision.md`, specs, ADRs), the history. Never ask what
   they can answer. Done when every remaining unknown is a decision.
3. **Decide what you can.** A reversible choice within the request: take the sensible option and state it
   as an assumption, in one line. Keep for the user only product intent, priorities, taste, risk they own.
4. **Ask in one batch** of three or four questions, through the harness's question tool when it has one.
   Each stands alone, offers two to four real options with their consequence, recommendation first.
   Act on the answers, then ask only what is still open. Done when nothing open would change the plan.
5. **Write it down** where the next session finds it. M: a short spec (problem, acceptance criteria as
   Given/When/Then, out of scope, test seams) in `docs/specs/<slug>.md` from `spec-template.md`; L: every
   section, and an ADR (`architecture`) for each hard-to-reverse choice. `architecture` helps when the module shape is
   the question. On any work that touches a screen, `frontend-ui`'s visual criteria (direction, no raw
   native control, states, screenshots) go in the spec next to the functional ones.

## When a human must say yes

Only for what is costly to undo: size L, a product decision, production, data, security, or a protected
zone. Everything else goes on the recommendation and the stated assumptions. With nobody to answer (a
headless run), apply the recommendation, mark it "decided by the agent", and keep going; the gated
decisions wait.

Done when the size, the decisions and the assumptions are written, and the gated ones are accepted.
Next: `plan`.
