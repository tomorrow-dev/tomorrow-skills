# UX writing: the words of the interface

Read when writing or reviewing button labels, link text, error and success messages, empty states,
confirmations, onboarding hints, or the terms used across a product. Marketing and landing copy is
`gtm`; documentation prose is `docs`.

Sources: Nielsen Norman Group, "Error-Message Guidelines" (2001, updated 2023), "Better Link Labels"
(2023), "Designing Empty States in Complex Applications" (2020), "Confirmation Dialogs Can Prevent User
Errors" (2018) (nngroup.com, re-read 2026-12); GOV.UK Design System and "Writing for GOV.UK" style guide
(2026-12); Google Material Design 3, "Writing" (m3.material.io, 2026-12); Microsoft Writing Style Guide,
"UI text" (learn.microsoft.com/style-guide, 2026-12); Kinneret Yifrah, "Microcopy: The Complete Guide"
(2nd ed., 2019); Torrey Podmajersky, "Strategic Writing for UX" (2019); WCAG 2.2 SC 2.4.4, 2.4.6, 3.2.4,
3.3.1, 3.3.3.

## Contents

1. Principles
2. Buttons and actions
3. Links
4. Error messages
5. Success, progress and toasts
6. Empty states
7. Confirmations and destructive actions
8. Consistency: one word per thing
9. Tone, numbers, dates, inclusive language
10. Reviewing copy: the checks
11. Before and after

## 1. Principles

- **Purposeful**: each string helps the user do the next thing. Cut what does not.
- **Concise**: front-load the key words; people scan the first two words of a line.
- **Conversational and specific**: the user's words, not the system's ("Payment failed", not
  "Transaction error 402"). Codes go in a "Details" area for support.
- **Clear over clever**: jokes do not translate and wear thin in errors.
- Write the string while designing the screen, not after: copy that does not fit is a design problem.

## 2. Buttons and actions

- **Verb plus object** that says what happens: "Save changes", "Send invoice", "Delete 3 files", "Pay
  48.00 EUR". Avoid "OK", "Yes", "Submit", "Continue" when a specific verb exists.
- The label matches the outcome and the heading: a dialog titled "Delete project?" has "Delete project"
  and "Keep project", not "Yes"/"No".
- Primary action once per view; secondary actions look secondary.
- Sentence case. No trailing punctuation, no arrows or emoji as meaning.
- Icon-only buttons have an accessible name with the same verb ("Delete row 4", "Close").

## 3. Links

- The link text alone says where it goes (2.4.4): "Read the refund policy", not "click here", "here",
  "more" or a bare URL. Screen reader users list links out of context.
- Distinct destinations have distinct text; identical text goes to the same place.
- Say when a link opens a new tab, downloads a file or leaves the site: "Invoice (PDF, 120 KB)".
- Do not make a whole card one long link; link the title and keep other actions separate.

## 4. Error messages

A good error is **visible, specific and constructive**:
1. Say what happened, in plain words: "We couldn't save your changes".
2. Say why if it helps and is known: "because you're offline".
3. Say how to fix it: "Check your connection and try again". Offer the action (a "Try again" button).

Rules:
- Never blame the user ("You entered an invalid…"), never shout (caps, exclamation marks), never be vague
  ("Something went wrong" alone), never expose internals (stack traces, SQL, "null").
- Field errors say what to enter: "Enter a date in the future", "Enter a postcode, like 75011". Use the
  same wording for the same rule everywhere.
- Distinguish "missing" from "wrong format": "Enter your email address" versus "Enter an email address in
  the correct format, like name@example.com".
- Keep the user's input, place the message where the problem is (`forms.md`), and do not rely on colour.

## 5. Success, progress and toasts

- Confirm the outcome, briefly and specifically: "Invoice sent to anna@acme.com", with "Undo" when
  possible. No "Success!" alone.
- Progress says what is happening and, when long, how long: "Uploading 3 of 12 files".
- Toasts are for non-critical confirmations; critical information stays on the page (`apg-patterns.md`
  section 9 for announcements).

## 6. Empty states

An empty screen is the first impression of a feature. It says:
1. What will be here ("Your invoices appear here").
2. Why it is empty when that is not obvious (no results for a filter, no permission, first use).
3. The next action, as a button ("Create your first invoice"), or how to clear the filter ("No orders
   match 'refund'. Clear the search").

Distinguish first use, no results, cleared (inbox zero), and error (failed to load: say so, offer retry);
never show "No data" for a failed request.

## 7. Confirmations and destructive actions

- Ask only for actions that are destructive and not undoable; otherwise do it and offer "Undo" (cheaper
  for everyone, and confirmations get clicked through by habit).
- The question names the object and the consequence: "Delete 'Website redesign'? Its 14 tasks are deleted
  too. You can't undo this."
- Buttons repeat the verb ("Delete project" / "Keep project"); the safe option gets initial focus.
- For severe actions (delete an organisation), ask the user to type the name.

## 8. Consistency: one word per thing

- Keep a short glossary: one term per concept ("workspace", never also "team" or "org"), one verb per
  action ("remove" from a list versus "delete" for good). Same function, same name and icon (3.2.4).
- Match the user's vocabulary (from support tickets and interviews), not the database's.
- Label and heading of the same thing use the same words; navigation label equals page heading.

## 9. Tone, numbers, dates, inclusive language

- Tone adapts to the moment: neutral and calm in errors and money, warmer in onboarding and success.
- Numbers as digits, units explicit, locale formatting with `Intl` (dates, currency, plural rules with
  `Intl.PluralRules`): "1 file", "2 files", never "1 file(s)".
- Dates unambiguous: "3 March 2026" or relative ("2 hours ago") with the full date on hover/focus.
- Inclusive and plain: no idioms, no gendered defaults, no ability metaphors ("blind spot"); reading level
  of a 12-14 year old for general audiences; avoid jargon or define it.
- Write for translation: full sentences in one string (no concatenated fragments), room for 30-40% longer
  text, no text in images.

## 10. Reviewing copy: the checks

- Every button: a verb that names the outcome. Every link: meaningful alone.
- Every error: what, why (if useful), how to fix; no blame; no internal code alone.
- Every empty state: what goes here and the first action.
- Every destructive confirmation: names the object, the consequence, and repeats the verb on the button.
- One term per concept across the diff; no "click here", "OK", "Submit", "Invalid input",
  "Something went wrong" alone. `grep -rnE '>(OK|Submit|Click here|here)<|Something went wrong|Invalid input'`
  over the changed templates finds the usual suspects.

## 11. Before and after

| Before | After |
|---|---|
| Button "Submit" on a sign-up form | "Create account" |
| "Error: invalid input" | "Enter an email address in the correct format, like name@example.com" |
| "Something went wrong" | "We couldn't load your invoices. Check your connection and try again." [Try again] |
| "Are you sure?" [OK] [Cancel] | "Delete 'Q3 report'? You can't undo this." [Delete report] [Keep report] |
| "No data" | "No invoices yet. Invoices you send appear here." [Create invoice] |
| "Click here to read our policy" | "Read our refund policy" |
| "Success!" | "Changes saved" |
