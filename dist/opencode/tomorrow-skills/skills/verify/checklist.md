# Done: verify

- [ ] The project's verification ran after the last edit and exited 0: its command and summary line are quoted in the report.
- [ ] Each acceptance criterion has its evidence or "not verified" with a reason: manual, against the task's criteria.
- [ ] Each line of the active hub's `checklist.md` is proved or marked manual: run each line's command.
- [ ] A subagent's success is backed by a diff in scope: `scripts/diff-after-agent.sh <base> <paths>` exits 0.
- [ ] No red-flag phrase precedes the evidence: `grep -niE 'should (work|pass)|looks good|probably' <report>` finds nothing.
- [ ] What could not be verified is said plainly: manual.
