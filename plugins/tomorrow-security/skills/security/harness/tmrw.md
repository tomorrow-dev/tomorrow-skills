## In Tomorrow Code

- **Router.** Tomorrow Code's router may inject this core when a turn touches auth, input handling,
  secrets, dependencies, payments or an LLM with tools; the steps apply unchanged.
- **Security agent.** The `security` agent ships with `tomorrow.role: security`: Tomorrow Code runs it in a
  fresh context on size L tickets and on protected zones, and reads its first line (`VERDICT: block` or
  `VERDICT: ok`) to send the ticket back to its author. Step 4 is that run; do not repeat it in the same
  ticket.
- **Review and Verify tools.** When Tomorrow Code declares its Review tool, step 4 goes through it with the
  `security` agent. Its Verify tool runs the project's check; the scans of step 3 still run, and their
  exit 3 (tool missing) is written in the ticket as unassessed.
- **Tickets.** A blocking finding goes to the ticket as a comment with its fix; a critical issue found
  outside the ticket's scope becomes a new ticket at the top of Ready, never a change in the current one.
- **Protected zones.** `.tomorrow-skills/protected` is the same file Tomorrow Code reads to require a human
  approval before merge.
