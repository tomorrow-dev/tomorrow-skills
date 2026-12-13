## In Tomorrow Code

- **Router.** Tomorrow Code's router may inject this core when a turn touches a form, an interactive
  component or interface copy; the steps apply unchanged.
- **Ticket criteria.** A ticket that adds or changes UI carries "0 Critical and 0 Serious on the changed
  pages" and the keyboard walk as acceptance criteria. Passes the session cannot run (screen reader,
  forced colors on a real device) go to the ticket as "manual, untested", with the pages to check; they
  never block the session and are never marked done.
- **Verify tool.** When Tomorrow Code declares its Verify tool, it runs the project's check, which includes
  the end-to-end axe checks if the project has them; `scripts/audit-a11y.sh` still runs on the changed
  pages, and its exit 2 or 3 is written in the ticket as unassessed.
- **Review tool.** The heuristic review of a new journey goes to the Review tool's fresh context with the
  user, the task and the URL; its findings with severity 3 or 4 become ticket comments before merge.
- **Browser agent.** When the `tomorrow-ui` module's `browser` agent is available, it does the keyboard
  walk and the screenshots at 200% zoom in a fresh context; check each finding before acting on it.
