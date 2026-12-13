# Writing a Tomorrow Skills skill

The house style of every v2 skill and agent (ADR 0035 point 12). It borrows from Matt Pocock's skills
(principles with their why, completion criteria, progressive disclosure) and from Superpowers (a few
iron laws, held without exception). It copies neither. The worked example is
[`src/tomorrow-skills/skills/verify/SKILL.md`](../../src/tomorrow-skills/skills/verify/SKILL.md).

## Trust the model

A skill gives a strong model what it cannot know: this team's bar, the reasons behind it, and the
traps. Then it gets out of the way.

- **Explain why.** A rule with its reason survives the case it did not foresee; a bare rule gets
  followed to the letter or argued around.
- **Leave the judgment.** Say what good looks like and what it costs to get wrong. Do not script every
  branch.
- **No MUST, ALWAYS or NEVER in capitals**, except for the three iron laws below. Shouting everything
  makes nothing stand out.
- **Free answers.** Never impose a reply template, a table or a verdict block. Fix a format only where a
  program reads it (the commit message).

## The three iron laws

These hold in every skill that touches them, worded the same way, with no exception and no "unless":

1. **No fix without a root cause.** Reproduce, explain why it happens, then change the code.
2. **No "done" without proof.** The checks ran in this session and their output says they pass.
3. **No secret committed.** Credentials live in the environment or a secret store.

The git hooks hold the third mechanically; the first two are judgment, so the skills hold them.

## Shape

- **Frontmatter:** `name`, `description`, `invocation`.
  - `description` is the pointer the model reads every turn. Lead with the action, list each distinct
    case that should trigger it once, and cut what the body already says.
  - `invocation: auto` is earned by measurement (ADR 0038): the description names concrete signals
    (file globs, imports, intents) and "Not for …" near-misses, and the trigger eval scores at least 0.8 on
    positives and at most 0.2 on near-misses. Otherwise the skill ships `invocation: explicit`. Rare or meta
    workflows (go-to-market, skill authoring, multi-repo) stay explicit.
  - `stacks: [nextjs, supabase, …]` pulls the matching sections of `src/_stacks/` into the hub at build time.
- **Steps end on a completion criterion** the model can check: "every acceptance criterion has a test
  that was seen failing", not "understand the code". The more exhaustive the criterion, the more
  thorough the work.
- **Under about 100 lines, under 2k tokens.** `SKILL.md` is the core a harness router may inject
  as-is. It holds the rules, their why, and a symptom-to-reference table. Reference material goes into
  `references/*.md`, one level deep, each linked with the condition for reading it.
- **Hub layout:** `SKILL.md`, `references/`, `scripts/` (with `--help`, explicit exit codes and a shell test
  each; a missing tool is skipped cleanly), `checklist.md` (each done criterion paired with a command or a
  grep; untested items are marked manual), and `evals/evals.json` plus `evals/triggers.json`.
- **Complete:** the hub covers its whole domain. `references/coverage.md` maps every practice of its
  research section, every stack and every common failure to the reference holding it, or says why it was
  left out. Thin references are the usual gap: a reference holds the full method, worked examples, the
  rationalisations and red flags, and the edge cases.
- **Sources:** a reference names the sources it distils and dates the tool and API versions it relies on.
  Rewrite, never copy.
- **Provider-agnostic.** No model, provider or vendor tool name in the core: the skill reads the same to
  any agent of any provider. What only one harness offers (Tomorrow Code's Ticket, Verify and Review tools,
  for instance) goes into `harness/<harness>.md`, which the build appends to that harness's package only.
- **Harness-neutral words.** "A subagent in a fresh context", not a tool name; "the tracker", not GitHub
  Projects; `tomorrow-skills <command>` for the CLI. The build adapts the package to each harness.

## Fresh context

Review and security need eyes that did not write the code. A skill asks for a subagent with a fresh
context where the harness has one. Otherwise it runs the same agent in a new headless session
(`tomorrow-skills review` does that). It never reviews its own diff in the same context and calls it
independent.

## The harness first, then the portable path

A process skill (`frame`, `plan`, `execute`, `code-quality` in review mode, `finish`, `verify`) opens with one short "Under a
harness that ..." paragraph: when the harness declares the capability (a planner, a cold review, workflows,
tickets and a backlog, workspaces, a declared verification), the skill hands the step to it; otherwise the
steps below run. Under a ticket harness, a question goes to the ticket and never blocks the session, and the
ticket's sheet and the project's rules win over the skill. A rule the harness already enforces (the commit
format, its own trailers) is not restated beyond a pointer.

## Proportionate gates

A human gate only for what is costly to undo: size L, a product, production, data or security decision, a
protected zone. Everything else goes on a recommendation, with the assumptions stated in a line.

## Before merging a skill

- It reads well to someone who has never seen v1.
- Its description triggers on the cases it handles and on nothing else: `tomorrow-skills eval <hub>`
  shows the trigger scores, and the behaviour evals beat the run without the hub.
- `validate-skill.sh` is green.
- Every step has a completion criterion.
- `bin/tomorrow-skills build` ran, and the generated packages are committed with it.
