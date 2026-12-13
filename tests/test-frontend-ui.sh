#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

S=$(dirname "$SM")/../src/tomorrow-ui/skills/frontend-ui/scripts
L=$S/slop-lint.sh
U=$S/ui-check.sh

# slop-lint
sandbox
expect "slop: --help exits 0" 0 "$L" --help
expect "slop: a missing file is a usage error" 64 "$L" nope.tsx
cat >Clean.tsx <<'EOF'
export function Hero() {
  return (
    <section className="min-h-dvh bg-background text-foreground">
      <h1 className="text-balance font-display">Invoices your clients pay on time</h1>
      <button className="bg-primary text-primary-foreground transition-[opacity,transform] duration-150 ease-out outline-none focus-visible:ring-2">
        Send your first invoice
      </button>
      <p>From 14 Dec → 18 Dec</p>
    </section>
  );
}
EOF
cat >tokens.css <<'EOF'
:root { --accent: #2f5bd3; --bg: #f7f7f5; }
.card { color: var(--text); transition: opacity 150ms ease-out; }
EOF
expect "slop: clean files pass" 0 "$L" Clean.tsx tokens.css
contains "slop: says what it read" "ok: no slop finding in 2 file(s)"
cat >Slop.tsx <<'EOF'
import { Inter } from "next/font/google";
export function Hero() {
  return (
    <section className="h-screen bg-gradient-to-r from-purple-600 to-blue-500">
      <p className="uppercase tracking-widest text-xs">New</p>
      <h1 className="bg-clip-text text-transparent">Ship faster</h1>
      <button style={{ color: "#ffffff" }} className="transition-all z-[9999] outline-none">Get started →</button>
      <div className="bg-[#d97757]">Lorem ipsum</div>
      <div className="bg-[#123456]">ok</div> {/* slop: allow the brand swatch, DESIGN.md */}
    </section>
  );
}
EOF
expect "slop: tells fail" 1 "$L" Slop.tsx
contains "slop: a generic font by habit" "Slop.tsx:1: default-font"
contains "slop: 100vh layout" "Slop.tsx:4: vh-height"
contains "slop: purple gradient" "Slop.tsx:4: purple-gradient"
contains "slop: all-caps eyebrow" "Slop.tsx:5: caps-eyebrow"
contains "slop: gradient text" "Slop.tsx:6: gradient-text"
contains "slop: literal colour in a component" "Slop.tsx:7: raw-hex"
contains "slop: transition all" "Slop.tsx:7: transition-all"
contains "slop: magic z-index" "Slop.tsx:7: magic-z-index"
contains "slop: focus removed" "Slop.tsx:7: focus-removed"
contains "slop: arrow on the call to action" "Slop.tsx:7: arrow-cta"
contains "slop: terracotta" "Slop.tsx:8: terracotta-accent"
contains "slop: placeholder copy" "Slop.tsx:8: placeholder-copy"
printf '%s' "$OUT" >out.txt
expect "slop: an allowed line is skipped" 1 grep -q "Slop.tsx:9:" out.txt
cat >bad.css <<'EOF'
:root { --accent: #2f5bd3; }
.btn { background: #2f5bd3; transition: all .3s; z-index: 9999; height: 100vh; }
.btn:focus { outline: none; }
EOF
expect "slop: CSS outside tokens fails" 1 "$L" bad.css
contains "slop: hex in a declaration" "bad.css:2: raw-hex"
contains "slop: CSS transition all" "bad.css:2: transition-all"
contains "slop: CSS z-index" "bad.css:2: magic-z-index"
contains "slop: CSS outline none" "bad.css:3: focus-removed"
printf '%s' "$OUT" >out.txt
expect "slop: custom properties hold hex" 1 grep -q "bad.css:1:" out.txt
git add Clean.tsx tokens.css && git commit -qm "ui"
expect "slop: without files, reads the tracked UI files" 0 "$L"

# ui-check
sandbox
expect "ui-check: --help exits 0" 0 "$U" --help
expect "ui-check: no URL is a usage error" 64 "$U"
expect "ui-check: bad widths are a usage error" 64 "$U" http://localhost:3000 --widths wide
expect "ui-check: missing Node is skipped with exit 3" 3 env UI_CHECK_NODE=/nonexistent/node "$U" http://localhost:3000
contains "ui-check: says what is missing" "Node.js not found"
mkdir fake
printf '#!/usr/bin/env bash\ncat >/dev/null\necho "args: $*"\necho "360: overflow: page is 600px wide"\nexit 1\n' >fake/node
chmod +x fake/node
expect "ui-check: findings pass through" 1 env UI_CHECK_NODE="$PWD/fake/node" "$U" http://localhost:3000 --widths 320,1440 --min-target 44
contains "ui-check: passes the widths and the minimum" "args: - http://localhost:3000 320,1440 44"
printf '#!/usr/bin/env bash\ncat >/dev/null\necho "skip: Playwright not found here" >&2\nexit 3\n' >fake/node
expect "ui-check: missing Playwright is exit 3" 3 env UI_CHECK_NODE="$PWD/fake/node" "$U" http://localhost:3000

done_testing
