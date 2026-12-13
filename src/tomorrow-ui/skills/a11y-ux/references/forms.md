# Accessible forms

Read when building or reviewing a form: sign-up, sign-in, checkout, settings, search, a multi-step flow,
or any validation and error message.

Sources: W3C WAI "Forms Tutorial" (www.w3.org/WAI/tutorials/forms/, re-read 2026-12); WCAG 2.2 SC 1.3.1,
1.3.5, 2.5.3, 3.3.1-3.3.4, 3.3.7, 3.3.8 (Recommendation 2023-10-05, updated 2024-12-12); GOV.UK Design
System, "Error message", "Error summary" and "Validation" patterns (design-system.service.gov.uk,
2026-12); Adam Silver, "Form Design Patterns" (2018); Luke Wroblewski, "Web Form Design" (2008);
Adrian Roselli, "Don't disable form controls" (2024) and "Avoid default field validation" (2019); HTML
Living Standard, autofill tokens (html.spec.whatwg.org/#autofill, 2026-12); Apple and Android input zoom
behaviour (iOS Safari zooms on focus below 16px).

## Contents

1. Labels and hints
2. Field types, autocomplete and mobile keyboards
3. Required, optional and groups
4. Validation: when
5. Error messages: where and how
6. Submitting
7. Multi-step and long forms
8. Authentication forms
9. A worked example
10. Red flags

## 1. Labels and hints

- Every field has a visible `<label for>` (or wraps the input). A placeholder is not a label: it disappears
  on typing, has low contrast, and is often not read as the name.
- Hints (format, constraints) sit between the label and the field, linked with `aria-describedby`, so they
  are read on focus: "Must be at least 12 characters".
- The accessible name contains the visible label (2.5.3) so voice users can say "click Email".
- Labels above fields scan fastest and survive narrow screens and zoom.
- One question per field; split a full name only when you have a real reason (and know cultures differ).

## 2. Field types, autocomplete and mobile keyboards

| Data | Markup |
|---|---|
| Email | `type="email" autocomplete="email" spellcheck="false"` |
| Phone | `type="tel" autocomplete="tel"` |
| One-time code | `inputmode="numeric" autocomplete="one-time-code"` |
| Card number | `inputmode="numeric" autocomplete="cc-number"` (not `type="number"`: it drops leading zeros and adds spinners) |
| Postcode | `autocomplete="postal-code"`, text (some contain letters) |
| New password | `type="password" autocomplete="new-password"` plus a show-password button |
| Current password | `autocomplete="current-password"` |
| Name, address | `given-name`, `family-name`, `street-address`, `address-line1`, `country-name` |

- `autocomplete` is a WCAG requirement on personal data (1.3.5) and the cheapest speed-up in a form.
- Input text at **16px or more**: iOS zooms the page on focus below that, and it is easier to read.
- Dates: three fields (day, month, year) or a text field with a format hint for known dates (birth date);
  a date picker only for near dates, and it keeps typing possible.
- **Paste is allowed** everywhere, passwords and codes included (3.3.8); never `onpaste="return false"`.

## 3. Required, optional and groups

- Mark the exception: if most fields are required, mark the optional ones "(optional)"; otherwise mark
  required ones in text. An asterisk alone needs a legend, and `required` (or `aria-required="true"`)
  on the input.
- Radio buttons and checkbox sets go in a `<fieldset>` with a `<legend>` that asks the question.
- Do not ask for what you do not need; every field costs completion.

## 4. Validation: when

- Validate **on submit**, then re-validate a field in error as the user fixes it (on input or blur).
  Validating on blur before the user finished punishes tabbing through; validating on each keystroke of
  an empty form shouts errors before they type.
- Inline "success" ticks are optional; password strength rules shown as a live checklist help.
- Keep the browser's native validation bubbles off (`novalidate`) when you render your own messages: the
  bubbles vanish, cannot be styled for zoom, and differ between browsers. Keep `required` and `type` for
  semantics.
- Server errors (email taken, card declined) come back into the same pattern as client errors.

## 5. Error messages: where and how

- The message sits **next to the field** (above the input, under the label, so it is read before typing
  and not hidden by the mobile keyboard), in text with an icon, not colour alone.
- The input gets `aria-invalid="true"` and `aria-describedby` that includes the error's id (and the
  hint's).
- On submit with errors, **move focus to the first field in error**, or, for forms longer than a screen,
  to an **error summary** at the top (`role="alert"` or a heading with `tabindex="-1"` that receives
  focus) listing each error as a link to its field. Prefix the page `<title>` with "Error: ".
- The message says what is wrong and how to fix it: "Enter an email address in the correct format, like
  name@example.com", not "Invalid input" (wording in `ux-writing.md`).
- **Keep what the user typed**, including on server errors. Clearing a password after a failed sign-in is
  acceptable; clearing a long form is not.
- Do not disable focus outlines on invalid fields; red border plus 3:1 contrast plus the message.

## 6. Submitting

- The submit button is **enabled from the start**. A disabled button gives no reason, is often skipped by
  screen readers, and leaves the user stuck; submitting reveals what is missing.
- The label names the action: "Create account", "Pay 48.00 EUR".
- While sending: keep the button focusable, set `aria-disabled="true"` or ignore double submits in code,
  show progress text ("Saving…") in a live region, and announce the outcome.
- Destructive or financial submits are reversible, reviewable or confirmed (3.3.4).
- Enter in a text field submits the form; do not break it.

## 7. Multi-step and long forms

- Show progress ("Step 2 of 4: Delivery"), in the heading and `<title>`; move focus to the new step's
  heading on each step.
- Never ask again for what an earlier step collected (3.3.7): prefill, or a "Same as billing address"
  checkbox.
- Save progress for long forms; warn before a session timeout and allow extending (2.2.1).
- A review step before a binding submit, with "Change" links back to each answer.

## 8. Authentication forms

- Email or username and password fields with the right `autocomplete` tokens so password managers fill
  them; a show-password toggle (`aria-pressed`) instead of a confirm-password field.
- No cognitive function test without an alternative (3.3.8): allow paste, support password managers and
  passkeys (WebAuthn), magic links or one-time codes with `autocomplete="one-time-code"`. A CAPTCHA asking
  to transcribe distorted text or solve a puzzle fails unless another method exists; object-recognition
  and personal-content tests are allowed at AA.
- One-time code inputs: one field (not six boxes), or boxes that accept a paste of the whole code.
- Error after sign-in fails: generic for security ("Email or password is wrong"), with a reset link.

## 9. A worked example

```html
<form novalidate action="/signup" method="post">
  <div class="error-summary" role="alert" tabindex="-1" id="errors" hidden>
    <h2>There is a problem</h2>
    <ul><li><a href="#email">Enter an email address in the correct format, like name@example.com</a></li></ul>
  </div>

  <label for="email">Email address</label>
  <p id="email-error" class="field-error"><span aria-hidden="true">⚠</span> Enter an email address in the
    correct format, like name@example.com</p>
  <input id="email" name="email" type="email" autocomplete="email" spellcheck="false"
         aria-invalid="true" aria-describedby="email-error" value="name@example">

  <label for="password">Password</label>
  <p id="password-hint">At least 12 characters</p>
  <input id="password" name="password" type="password" autocomplete="new-password"
         aria-describedby="password-hint">
  <button type="button" aria-pressed="false" aria-controls="password">Show password</button>

  <button type="submit">Create account</button>
</form>
```

On submit with errors: render the messages, set `aria-invalid`, focus the summary (long forms) or the first
invalid field (short ones), and keep the values.

## 10. Red flags

- `placeholder` used as the label; label not associated (`for` missing or wrong id).
- Errors shown only as a red border or a toast; generic "Invalid input"; errors at the top only, with no
  link to the field.
- Submit `disabled` until the form is valid.
- `onpaste` blocked, `autocomplete="off"` on personal data or passwords.
- Inputs at 14px on mobile; custom selects that cannot be typed into.
- The form clears after a server error; focus left on the submit button with no announcement.
- Asking for the email twice ("confirm email") or the address again in a later step.
