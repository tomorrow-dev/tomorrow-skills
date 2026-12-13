# Rationalisations and red flags

Read when you feel the pull to skip the check, approve under pressure, or report a finding you did not
prove.

Sources (read 2026-12-13): trailofbits/skills <https://github.com/trailofbits/skills> (rationalisations to
reject); obra/superpowers <https://github.com/obra/superpowers> (rationalisation tables, pressure tests);
Tomorrow Skills iron laws.

## Skipping or softening the review

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "It's a small change." | Risk is not size. One removed `where userId` leaks every record. | Classify by risk; review the high-risk hunks. |
| "It's internal, behind the VPN." | Internal networks get breached; SSRF and phished laptops reach them. | Review it as if exposed; note the assumption. |
| "Demo in ten minutes, just say LGTM." | A demo deploys. An auth bypass in a demo build is still an auth bypass. | Block on critical and high; offer the smallest fix. |
| "The frontend hides that button." | The API still answers to curl. | Check on the server. |
| "We'll add the check later." | Later rarely comes before an attacker. | The check ships with the route, with its IDOR test. |
| "The scanner found nothing." | Scanners miss logic bugs, and a skipped scanner found nothing because it did not run. | Read the code; mark skipped scans unassessed. |
| "gitleaks isn't installed, so it's clean." | Missing data is not evidence. | Say "unassessed"; run it elsewhere or install it. |
| "I deleted the key in the next commit." | It is in the history and in every clone. | Rotate it now, then purge. |
| "It's only a test key." | Test keys often reach real accounts, and the habit ships live ones. | Environment variable anyway. |
| "The model is told not to do that." | Prompt instructions are not a security boundary. | Enforce in the tool. |
| "Nobody would guess the UUID." | Ids leak in URLs, logs and shared links. | Check ownership. |

## Over-reporting

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "Better safe: list everything that could be a problem." | Noise hides the real finding and burns the author's time. | Report 0.8+ confidence with a source → sink path only. |
| "No rate limit, that's a finding." | Excluded unless it guards credentials or money. | Drop it or note it as hardening. |
| "It looks like SQL injection." | An ORM or bound parameter may already stop it. | Trace the path; try to disprove it first. |
| "A clean report looks lazy." | A clean diff deserves "nothing blocks", with what you checked. | Say what was checked and why it holds. |

## Red flags in your draft

- "potential", "might", "could allow" with no attacker and no input named;
- a severity without a reason; a finding without `file:line`;
- "LGTM" or "safe to merge" before the scans ran or with one unassessed;
- a critical finding you did not re-read after a subagent raised it.
