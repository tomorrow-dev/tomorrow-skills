#!/usr/bin/env bash
# ui-check.sh <url> [--widths 360,768,1440] [--min-target 24]
# Loads the page in Chromium at each width and reports, one "width: rule: detail" per finding:
# overflow (the page scrolls sideways) and small-target (a visible control under the minimum size, outside
# running text). Under 768px wide, targets under 44px are listed as "warn" and do not fail.
# Needs Node.js and Playwright resolvable from the current directory (@playwright/test or playwright).
# Exit: 0 no finding; 1 findings; 3 Node or Playwright missing; 64 usage error.
set -uo pipefail

usage() { sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; }
url="" widths=360,768,1440 min=24
while [ $# -gt 0 ]; do
  case $1 in
    -h | --help) usage; exit 0 ;;
    --widths) widths=${2:-}; shift 2 || { usage >&2; exit 64; } ;;
    --min-target) min=${2:-}; shift 2 || { usage >&2; exit 64; } ;;
    -*) usage >&2; exit 64 ;;
    *) [ -z "$url" ] || { usage >&2; exit 64; }; url=$1; shift ;;
  esac
done
[ -n "$url" ] || { usage >&2; exit 64; }
[[ $widths =~ ^[0-9]+(,[0-9]+)*$ ]] || { echo "--widths takes numbers joined by commas" >&2; exit 64; }
[[ $min =~ ^[0-9]+$ ]] || { echo "--min-target takes a number of pixels" >&2; exit 64; }

node=${UI_CHECK_NODE:-node}
command -v "$node" >/dev/null 2>&1 || { echo "skip: Node.js not found, install it to run ui-check" >&2; exit 3; }

"$node" - "$url" "$widths" "$min" <<'JS'
const [url, widthList, minArg] = process.argv.slice(2);
let chromium;
for (const mod of ["playwright", "@playwright/test", "playwright-core"]) {
  try { ({ chromium } = require(require.resolve(mod, { paths: [process.cwd()] }))); break; } catch {}
}
if (!chromium) {
  console.error("skip: Playwright not found here: add @playwright/test, then npx playwright install chromium");
  process.exit(3);
}
const min = Number(minArg);
(async () => {
  let browser;
  try { browser = await chromium.launch(); } catch (e) {
    console.error("skip: Chromium did not start (npx playwright install chromium): " + e.message.split("\n")[0]);
    process.exit(3);
  }
  let failures = 0;
  for (const w of widthList.split(",").map(Number)) {
    const page = await browser.newPage({ viewport: { width: w, height: 900 } });
    try { await page.goto(url, { waitUntil: "networkidle", timeout: 30000 }); } catch (e) {
      console.log(`${w}: load: ${e.message.split("\n")[0]}`); failures++; await page.close(); continue;
    }
    const r = await page.evaluate(({ min, phone }) => {
      const out = [];
      const vw = document.documentElement.clientWidth;
      const sw = document.scrollingElement.scrollWidth;
      const name = (el) => {
        const id = el.id ? "#" + el.id : "";
        const cls = typeof el.className === "string" && el.className.trim()
          ? "." + el.className.trim().split(/\s+/).slice(0, 2).join(".") : "";
        const label = (el.getAttribute("aria-label") || el.textContent || "").trim().slice(0, 30);
        return `${el.tagName.toLowerCase()}${id}${cls}${label ? ` "${label}"` : ""}`;
      };
      if (sw > vw) {
        const wide = [...document.body.querySelectorAll("*")]
          .filter((el) => el.getBoundingClientRect().right > vw + 1)
          .filter((el) => !el.parentElement || el.parentElement.getBoundingClientRect().right <= vw + 1)
          .slice(0, 5).map(name);
        out.push({ fail: true, rule: "overflow", detail: `page is ${sw}px wide in a ${vw}px viewport: ${wide.join(", ")}` });
      }
      const sel = "button, a[href], input:not([type=hidden]), select, textarea, summary, [role=button], [role=link], [role=checkbox], [role=switch], [role=tab], [role=menuitem]";
      for (const el of document.querySelectorAll(sel)) {
        const cs = getComputedStyle(el);
        if (cs.visibility === "hidden" || cs.display === "none") continue;
        const b = el.getBoundingClientRect();
        if (b.width === 0 && b.height === 0) continue;
        if (el.tagName === "A" && cs.display === "inline" && el.closest("p, li, td, dd, blockquote")) continue;
        const small = Math.min(b.width, b.height);
        if (small < min) out.push({ fail: true, rule: "small-target", detail: `${name(el)} is ${Math.round(b.width)}x${Math.round(b.height)}px, under ${min}px` });
        else if (phone && small < 44) out.push({ fail: false, rule: "small-target", detail: `${name(el)} is ${Math.round(b.width)}x${Math.round(b.height)}px, under 44px on a phone` });
      }
      return out;
    }, { min, phone: w < 768 });
    for (const f of r) {
      console.log(`${w}: ${f.fail ? "" : "warn "}${f.rule}: ${f.detail}`);
      if (f.fail) failures++;
    }
    await page.close();
  }
  await browser.close();
  if (failures) { console.log(`FAIL: ${failures} finding(s)`); process.exit(1); }
  console.log("ok: no overflow, no target under " + min + "px");
})();
JS
