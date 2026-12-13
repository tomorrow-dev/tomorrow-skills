## In Tomorrow Code

- **Method.** The core plugin's `tomorrow.method.review` names this hub: Tomorrow Code's autonomous work reviews
  with it. The mechanics stay Tomorrow Code's (worktrees, proofs, merge rules).
- **Reviewers before delivery.** When a turn that did work ends, Tomorrow Code runs every agent with a role on the
  diff since the base, in a fresh context: `reviewer` (this plugin) first, `security` when `tomorrow-security` is
  installed. A report starting with `VERDICT: block`, or with no verdict, sends the work back, up to three rounds.
  That run is the fresh-context review of step 3; do not start a second one in the same turn.
- **Review tool.** When Tomorrow Code declares its Review tool, it is the harness's cold review: hand it the base,
  spec and standards, and check its blocking findings against the code before acting.
- **Sizes.** A pull request of size `L` waits for a person (`boundary.sizes`); `scripts/diff-size.sh` over its
  limit is a reason to split before it gets there.
- **Hotspots and ratchet.** `tomorrow-skills hotspots` and `tomorrow-skills ratchet check|update` ship with the
  core plugin's `bin/`; `tomorrow-skills check` runs the ratchet when `.tomorrow-skills/ratchet` exists.
