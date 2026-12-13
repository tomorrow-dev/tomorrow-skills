# Done: security

- [ ] The change is pinned: `git diff --stat <base>...HEAD` is non-empty and the report names the base.
- [ ] Protected zones were listed: `tomorrow-skills protected <base>` ran; each hit names a human approver.
- [ ] Secrets scanned: `scripts/secrets-scan.sh <base>` exited 0, or each leak is rotated and removed; exit 3 is reported as unassessed.
- [ ] Static analysis: `scripts/sast.sh <base>` exited 0, or each finding is triaged; exit 3 is reported as unassessed.
- [ ] Dependencies: `tomorrow-skills audit` exited 0, or each vulnerable package has a reachability verdict and an upgrade.
- [ ] A fresh-context review ran: the `security` subagent or `tomorrow-skills review <base> --agent security`; its report is quoted.
- [ ] Each kept finding has `file:line`, a source → sink path, an attacker, confidence 0.8 or more, a CWE or ASVS id and a fix: `grep -cE 'CWE-[0-9]+|ASVS' <report>` is at least the number of findings.
- [ ] No unproved finding: `grep -niE '\b(potential|might|could)\b' <report>` finds no finding line without a path (manual read of each hit).
- [ ] A new subsystem or trust boundary has a STRIDE table with a mitigation or an owned accepted risk per letter: manual.
- [ ] Every new route or action that takes an id has an IDOR test (user B on user A's id): `grep -rnE 'other user|another user|forbidden|404' <tests>` near the route's test, else manual.
- [ ] The report says what blocks, what was checked clean, and what is unassessed: manual.
