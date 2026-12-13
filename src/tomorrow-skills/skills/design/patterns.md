# Component patterns

Starting points to adapt, not to paste: rename the tokens to the project's, keep the semantics and the
states. Plain HTML and CSS so they translate to any framework; when the project has a component library,
its component wins and these only say what it must cover.

## Tokens they assume

```css
:root {
  --bg: #f7f7f5; --surface: #ffffff; --text: #1d1f23; --muted: #5d636e; --line: #d9dbe0;
  --accent: #2f5bd3; --accent-text: #ffffff; --danger: #b42318;
  --s1: 4px; --s2: 8px; --s3: 12px; --s4: 16px; --s6: 24px; --s8: 32px;
  --r-control: 8px; --r-card: 12px; --h-control: 40px; --focus: 0 0 0 3px color-mix(in srgb, var(--accent) 35%, transparent);
}
@media (prefers-color-scheme: dark) { :root {
  --bg: #15171b; --surface: #1d2025; --text: #e8e9ec; --muted: #9aa0ab; --line: #333842;
  --accent: #7c9cf0; --accent-text: #0f1320; --danger: #f07a6e;
} }
```

## Buttons

```html
<button class="btn btn-primary">Save</button>
<button class="btn btn-secondary">Cancel</button>
<button class="btn btn-ghost">More</button>
<button class="btn btn-primary" aria-busy="true" disabled>Saving…</button>
```
```css
.btn { height: var(--h-control); padding: 0 var(--s4); border-radius: var(--r-control); font: inherit;
  font-weight: 600; border: 1px solid transparent; cursor: pointer; }
.btn:focus-visible { outline: none; box-shadow: var(--focus); }
.btn:disabled { opacity: .55; cursor: not-allowed; }
.btn-primary { background: var(--accent); color: var(--accent-text); }
.btn-primary:hover:not(:disabled) { background: color-mix(in srgb, var(--accent) 88%, var(--text)); }
.btn-secondary { background: var(--surface); color: var(--text); border-color: var(--line); }
.btn-ghost { background: transparent; color: var(--text); }
.btn-ghost:hover, .btn-secondary:hover { background: color-mix(in srgb, var(--text) 6%, transparent); }
```

## Field (text, number, date) with states

```html
<div class="field">
  <label for="start">Start date</label>
  <input id="start" type="date" class="control" aria-describedby="start-help start-err" aria-invalid="true">
  <p id="start-help" class="help">The first day you are away.</p>
  <p id="start-err" class="error">The start must be before the end.</p>
</div>
```
```css
.field { display: grid; gap: var(--s1); }
.field label { font-weight: 600; }
.control { height: var(--h-control); padding: 0 var(--s3); border: 1px solid var(--line);
  border-radius: var(--r-control); background: var(--surface); color: var(--text); font: inherit;
  color-scheme: light dark; }
.control:hover { border-color: var(--muted); }
.control:focus-visible { outline: none; border-color: var(--accent); box-shadow: var(--focus); }
.control[aria-invalid="true"] { border-color: var(--danger); }
.control:disabled { background: var(--bg); color: var(--muted); }
.help { color: var(--muted); font-size: .875rem; }
.error { color: var(--danger); font-size: .875rem; }
.field:not(:has([aria-invalid="true"])) .error { display: none; }
input[type="date"]::-webkit-calendar-picker-indicator { opacity: .6; cursor: pointer; }
```
The styled date input is the floor. Where the product leans on dates (booking, planning), use the
project's date picker: a button that opens a dialog grid, arrow keys between days, Escape closes, the
chosen date shown in the locale's words ("Mon 14 Dec"), never `mm/dd/yyyy`.

## Select

```html
<div class="field"><label for="kind">Kind</label>
  <div class="select"><select id="kind" class="control"><option>Holiday</option><option>Sick leave</option></select></div></div>
```
```css
.select { position: relative; }
.select select { appearance: none; width: 100%; padding-right: var(--s8); }
.select::after { content: ""; position: absolute; right: var(--s3); top: 50%; width: 8px; height: 8px;
  border: solid var(--muted); border-width: 0 2px 2px 0; transform: translateY(-70%) rotate(45deg); pointer-events: none; }
```
For search or more than about fifteen options: a combobox (ARIA APG pattern) with filtering.

## Choice: radio cards, checkbox, switch

```html
<div role="radiogroup" aria-labelledby="mode-l" class="choices">
  <span id="mode-l" class="group-label">Mode</span>
  <label class="choice"><input type="radio" name="mode" value="full" checked><span>Full day</span><small>8 hours</small></label>
  <label class="choice"><input type="radio" name="mode" value="half"><span>Half day</span><small>4 hours</small></label>
</div>
```
```css
.choices { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: var(--s2); border: 0; padding: 0; }
.choice { display: grid; gap: 2px; padding: var(--s3) var(--s4); border: 1px solid var(--line); border-radius: var(--r-control); cursor: pointer; }
.choice input { position: absolute; opacity: 0; }
.choice:has(input:checked) { border-color: var(--accent); background: color-mix(in srgb, var(--accent) 8%, var(--surface)); }
.choice:has(input:focus-visible) { box-shadow: var(--focus); }
.choice small { color: var(--muted); }
input[type="checkbox"].check { appearance: none; width: 18px; height: 18px; border: 1.5px solid var(--muted); border-radius: 4px; display: inline-grid; place-content: center; }
input[type="checkbox"].check:checked { background: var(--accent); border-color: var(--accent); }
input[type="checkbox"].check:checked::after { content: ""; width: 9px; height: 5px; border: solid var(--accent-text); border-width: 0 0 2px 2px; transform: rotate(-45deg) translate(1px, -1px); }
```
A `fieldset` is fine as markup; reset its border and padding and give its `legend` the group-label style.
A switch is a `button role="switch" aria-checked` for an immediate on/off setting, never inside a form
that needs Save.

## Tabs

```html
<div role="tablist" aria-label="Requests" class="tabs">
  <button role="tab" aria-selected="true" aria-controls="p1" id="t1">Pending</button>
  <button role="tab" aria-selected="false" aria-controls="p2" id="t2" tabindex="-1">Approved</button>
</div>
<section role="tabpanel" id="p1" aria-labelledby="t1">…</section>
```
```css
.tabs { display: flex; gap: var(--s4); border-bottom: 1px solid var(--line); }
.tabs [role="tab"] { padding: var(--s2) 0; background: none; border: 0; border-bottom: 2px solid transparent; color: var(--muted); font: inherit; font-weight: 600; }
.tabs [aria-selected="true"] { color: var(--text); border-bottom-color: var(--accent); }
```
Left and right arrows move the selection, Home and End jump (APG tabs pattern).

## Card and list row

```html
<article class="card"><h3>Ski week</h3><p class="muted">14–21 Feb · 5 days</p></article>
<ul class="rows"><li class="row"><div><strong>Ski week</strong><span class="muted">14–21 Feb</span></div>
  <span class="badge">Pending</span><button class="btn btn-ghost" aria-label="Actions for Ski week">⋯</button></li></ul>
```
```css
.card { background: var(--surface); border: 1px solid var(--line); border-radius: var(--r-card); padding: var(--s6); }
.rows { list-style: none; margin: 0; padding: 0; border: 1px solid var(--line); border-radius: var(--r-card); background: var(--surface); }
.row { display: grid; grid-template-columns: 1fr auto auto; align-items: center; gap: var(--s4); padding: var(--s3) var(--s4); min-height: 56px; }
.row + .row { border-top: 1px solid var(--line); }
.row div { display: grid; }
.row:hover { background: color-mix(in srgb, var(--text) 4%, transparent); }
.muted { color: var(--muted); }
.badge { padding: 2px var(--s2); border-radius: 999px; font-size: .8125rem; background: color-mix(in srgb, var(--accent) 12%, transparent); }
```
Use cards for things that stand alone; a list of comparable items is rows, not a grid of identical cards.

## Empty, loading, error

```html
<div class="state"><h3>No requests yet</h3><p class="muted">Ask for your first days off; your manager gets a notification.</p>
  <button class="btn btn-primary">New request</button></div>
<ul class="rows" aria-busy="true"><li class="row skeleton"><span></span></li><li class="row skeleton"><span></span></li></ul>
<div class="state" role="alert"><h3>Requests did not load</h3><p class="muted">The server did not answer. Your data is safe.</p>
  <button class="btn btn-secondary">Try again</button></div>
```
```css
.state { display: grid; justify-items: center; gap: var(--s2); text-align: center; padding: var(--s8) var(--s4); }
.skeleton span { display: block; height: 14px; width: 60%; border-radius: 4px; background: var(--line); animation: pulse 1.4s ease-in-out infinite; }
@keyframes pulse { 50% { opacity: .5; } }
@media (prefers-reduced-motion: reduce) { .skeleton span { animation: none; } }
```
