## In Tomorrow Code

- **Router.** Tomorrow Code's router may inject this core when a turn touches migrations, `*.sql`,
  `schema.prisma`, `supabase/`, a webhook route, Stripe calls, a queue or a cache; the steps apply
  unchanged. The `security` hub may be injected next to it on webhooks and policies: this hub builds the
  change, `security` reviews it.
- **Protected zones.** Migration folders (`supabase/migrations/**`, `migrations/**`) and payment code
  usually sit in `.tomorrow-skills/protected`: a ticket that touches them needs a human approval before
  merge, so say in the ticket which deploy each expand and contract step belongs to.
- **Verify tool.** When Tomorrow Code declares its Verify tool, it runs the project's check; the oracles of
  step 4 still run, and an exit 3 (squawk or psql missing) is written in the ticket as unassessed, never
  as passed.
- **Tickets.** A contract step (drop the old column, remove the dual write) is its own ticket, created in
  Ready with a "not before" note naming the release that stopped using the old shape. Never fold it into
  the expand ticket.
- **Review.** The Review tool's fresh context reads the migration first: a one-step rename, a missing
  `lock_timeout` or a table without RLS is a finding.
