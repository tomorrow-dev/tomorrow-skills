# Review comments

Read when writing review comments (in a pull request, a report, a brief), or when a comment you received was
unclear or hurtful.

Sources: Conventional Comments 1.0 <https://conventionalcomments.org/> (re-read 2026-12); Google Engineering
Practices, "How to write code review comments" and "Handling pushback in code reviews"
<https://google.github.io/eng-practices/review/reviewer/comments.html> (re-read 2026-12).

## 1. The format

```
<label> [decorations]: <subject>

[discussion]
```

- **label**: what kind of comment this is.
- **decorations** (optional, in parentheses, comma-separated): extra classification; the one that matters most is
  `blocking` or `non-blocking`.
- **subject**: the main message, one line.
- **discussion** (optional): the reasoning, context and next steps.

### Labels

| Label | Use it for |
|---|---|
| `praise:` | Something done well. At least one per review, sincere and specific |
| `nitpick:` | A trivial, preference-based request. Non-blocking by nature |
| `suggestion:` | A proposed improvement; say what and why, ideally with the code |
| `issue:` | A specific problem in the code; pair it with a suggestion when you can |
| `todo:` | A small, necessary change (a missing changelog line, a typo in an error message) |
| `question:` | You are not sure whether something is a problem; ask instead of asserting |
| `thought:` | An idea the review sparked, not a request; non-blocking |
| `chore:` | A process task before acceptance (run a migration check, update a ticket) |
| `note:` | Something the reader should notice; non-blocking |

Common decorations: `(blocking)`, `(non-blocking)`, `(if-minor)` (fix only if the change is small), and a domain
tag such as `(security)`, `(test)`, `(perf)`, `(a11y)`, `(ux)`.

Blocking is explicit on every `issue`, `suggestion` and `todo`, so the author knows exactly what stands between
them and the merge. When a team does not use the full format, the minimum is Google's: prefix optional comments
with `Nit:`, `Optional:` or `FYI:`.

## 2. Writing the comment (Google)

- **Be kind; comment on the code, never the person.** "This loop is O(n²) on `orders`", not "you wrote a slow loop".
- **Explain why.** The reason lets the author judge the trade-off, and teaches.
- **Point out the problem, and offer direction**: often a concrete fix; sometimes only the problem, when finding the
  fix is the author's learning. Do not redesign their change in the comment box.
- **Prefer code clarity over explanations**: "rename it" beats "add a comment explaining it" beats "reply to me".
- **One problem per comment**, anchored on the line. A summary comment at the top states the overall verdict and
  the two or three things that matter most.
- **Ask when unsure**, as a `question:`; do not phrase a guess as a defect.

## 3. Examples

```
issue (blocking): `total` is computed before coupons are applied, so the VAT line is too high.

`applyCoupons` runs at line 48, after `vat = subtotal * rate` at line 41. With coupon SAVE10 on a 100 € cart
(10 % off, 20 % VAT) the customer should pay 108 € and is charged 110 €. Move the VAT computation after the coupons.
```

```
suggestion (non-blocking): extract the retry loop into `withRetry(fn, attempts)`.

The same loop appears in `fetchUser` and `fetchOrders`; a third copy is coming with invoices.
```

```
nitpick: `d` → `dueDate`.
```

```
question (non-blocking): can `user.email` be null here?

The type says `string`, but the legacy import path creates users without one.
```

```
praise: the characterization tests on `process()` make this refactoring easy to trust.
```

## 4. Pushback

When the author disagrees, first consider whether they are right: they are closer to the code. If they are, say
so and resolve. If not, explain again with more context, and stay courteous. "I'll clean it up later" usually
means never: ask for the fix now unless it is a genuine emergency, and then for a ticket linked in the thread.
Escalate a stuck disagreement to the team (lead, ADR) rather than letting the change sit.

## Red flags

- `issue:` without a blocking decoration: the author has to guess.
- Every comment marked blocking.
- Sarcasm, "why didn't you just...", "obviously".
- A style preference the linter does not enforce, marked blocking.

## Checks

- Every comment opens with a label: `grep -vE '^(praise|nitpick|nit|suggestion|issue|todo|question|thought|chore|note)( \([a-z, -]+\))?:'`
  over the comment subjects prints nothing.
- Every `issue`, `suggestion` and `todo` says blocking or non-blocking:
  `grep -E '^(issue|suggestion|todo)' | grep -vE '\((non-)?blocking'` prints nothing.
