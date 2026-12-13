# Rationalisations and red flags

Read when tempted to ship without the audit or the keyboard walk, to reach for ARIA first, to call an
axe pass "accessible", or when someone asks to "just make it clickable" or to skip accessibility for now.

Sources: addyosmani/agent-skills `accessibility-engineering`, "Common Rationalizations" (read 2026-12);
W3C "Using ARIA" (www.w3.org/TR/using-aria/); WebAIM Million (2024 and 2025 editions: pages with ARIA show
more detected errors than pages without); Deque automated coverage report (2021); NN/g heuristics
(updated 2024-01-30).

| Excuse | Why it is wrong | Do instead |
|---|---|---|
| "Just add an onClick to the div, it's quicker." | A div gets no focus, no Enter or Space, no role; keyboard and screen reader users cannot use it. The button element costs less code. | `<button type="button">`, styled. |
| "axe is green, so it's accessible." | Tools catch a third to a half of the failures; focus return, keyboard traps and meaningful names are invisible to them. | Report "0 Critical and 0 Serious" plus the manual passes done; mark the rest manual, untested. |
| "We'll fix accessibility later." | Retrofitting touches every component built on the broken one; later costs more and in the EU it is a legal requirement now. | Native element and label now; it is the same amount of code. |
| "It's an internal tool." | Employees and contractors have disabilities too, and the same laws apply to workplaces. | Same bar. |
| "Screen reader users are a tiny minority." | Keyboard, zoom, contrast, captions and clear errors help many more people: the motor-impaired, the elderly, everyone in sunlight or in a hurry. | Same bar. |
| "Add aria-label everywhere." | ARIA overrides the visible text, breaks voice control when it differs (2.5.3), and does nothing for keyboard behaviour. | Visible labels; ARIA only where no native element fits. |
| "The design system handles it." | Primitives are accessible; compositions break them (no name on the icon button, focus returned to a removed element). | Test the composed component. |
| "The submit button is disabled until the form is valid; it's clearer." | It gives no reason, hides what is missing, and screen readers may skip it. | Keep it enabled; show errors on submit. |
| "Blocking paste on the password field is more secure." | It breaks password managers and fails 3.3.8; it pushes users to weaker passwords. | Allow paste; support password managers and passkeys. |
| "The modal closes, that's enough." | Without focus return the keyboard user is dropped at the top of the page and loses their place. | Return focus to the opener; test it with the keyboard. |
| "Placeholders are labels, the design has no room." | They vanish when typing and are low-contrast. | A visible label above the field. |
| "Users will understand 'Invalid input'." | They know something is wrong, not what or how to fix it. | Say what to enter and give an example. |
| "No time for the screen reader pass." | Fine, if said. Claiming it was done is not. | Write "screen reader: manual, untested" in the report. |
| "The audit script failed to run, so there are no errors." | A missing report is no evidence. | Fix the tool (ChromeDriver, Node version) and rerun; otherwise report unassessed. |

## Red flags in an answer

- "Accessible", "WCAG compliant" or "fully accessible" after only an automated run.
- `role="button"` or `tabindex="0"` added to a div instead of using a button.
- `outline: none` in the diff without a `:focus-visible` style.
- A modal implementation with no Escape handler or no stored opener.
- Error messages shown only in red or only in a toast.
- A heuristic review with no severity, or an audit with no manual line.
