## In Tomorrow Code

- **Router.** Tomorrow Code's router injects this core when a turn chooses between alternatives, adds a
  dependency, a schema or a public interface; the references load on demand from the table above.
- **Tickets.** A decision that is costly to undo is a human gate: the ADR goes in as `proposed`, the
  question ("accept the recommendation?") goes to the ticket and never blocks the session; work that
  depends on the decision waits, the rest goes on. The ticket links the ADR, and the ADR names the ticket
  in its `spec` field.
- **Sizes.** Every `L` ticket has at least one ADR; `boundary.sizes` already makes it wait for a person.
- **Verify tool.** When Tomorrow Code declares its Verify tool, it runs the project's check; add
  `scripts/adr-lint.sh --base <base>` and `scripts/api-lint.sh --base <base>` to `.tomorrow-skills/check`
  when the project has ADRs or an OpenAPI document, so the verification covers them.
- **Review.** The Review tool's fresh context flags a dependency, schema or public interface added without
  an ADR, and a single-implementation interface; check each finding against the diff before acting.
