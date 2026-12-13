#!/usr/bin/env bash
# slop-lint.sh [files...]
# Reports generated-design tells and token leaks, one "file:line: rule: line" per finding: purple-gradient,
# gradient-text, terracotta-accent, caps-eyebrow, arrow-cta, default-font, raw-hex, transition-all,
# vh-height, magic-z-index, focus-removed, placeholder-copy. Without files, reads every tracked UI file
# (*.tsx, *.jsx, *.vue, *.svelte, *.astro, *.html, *.css, *.scss). A line carrying "slop: allow" is
# skipped: put the reason next to it.
# Exit: 0 no finding; 1 findings; 64 usage error, or no file given outside a git repository.
set -uo pipefail

usage() { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; }
case "${1:-}" in -h | --help) usage; exit 0 ;; esac

ui_files='\.(tsx|jsx|vue|svelte|astro|html|css|scss)$'
files=()
if [ $# -gt 0 ]; then
  for f in "$@"; do
    [ -f "$f" ] || { echo "no such file: $f" >&2; exit 64; }
    files+=("$f")
  done
else
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "not a git repository: pass the files" >&2; exit 64; }
  while IFS= read -r f; do [ -f "$f" ] && files+=("$f"); done < <(git ls-files |
    grep -E "$ui_files" | grep -vE '(^|/)(node_modules|dist|build|\.next|out|vendor)/|\.min\.css$')
fi
[ "${#files[@]}" -gt 0 ] || { echo "ok: no UI file"; exit 0; }

hex='#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3,4})([^0-9a-zA-Z_-]|$)'
# name|scope|regex; scope: all, markup (not CSS), css.
rules=(
  "purple-gradient|all|(from|via)-(purple|violet|indigo|fuchsia)-[0-9]{2,3}|linear-gradient\([^)]*(purple|violet|indigo|#(7c3aed|8b5cf6|6366f1|a855f7|9333ea|4f46e5))"
  "gradient-text|all|bg-clip-text|background-clip:[[:space:]]*text"
  "terracotta-accent|all|#(d97757|cc785c|c96442|e07a5f|da7756)([^0-9a-fA-F]|$)|terracotta"
  "caps-eyebrow|all|uppercase[^\"'\`]*tracking-(wide|wider|widest|\[)|tracking-(wide|wider|widest|\[[^]]*\])[^\"'\`]*uppercase"
  "arrow-cta|markup|(→|&rarr;|&#8594;)[[:space:]]*</(button|Button|a|Link)>|<(button|Button|Link|a)[[:space:]>][^<]*(→|&rarr;|&#8594;)"
  "default-font|all|font-family:[[:space:]]*['\"]?(Inter|Roboto|Arial)['\",; ]|import[[:space:]]*\{[^}]*\b(Inter|Roboto)\b[^}]*\}[[:space:]]*from[[:space:]]*['\"]next/font/google"
  "raw-hex|markup|-\[$hex|(color|background|backgroundColor|borderColor|fill|stroke)[[:space:]]*[:=][[:space:]]*\{?[[:space:]]*['\"]$hex"
  "raw-hex|css|(^|[;{[:space:]])[a-z][a-z-]*[[:space:]]*:[^;]*$hex"
  "transition-all|all|transition-all|transition(-property)?:[[:space:]]*all"
  "vh-height|all|(^|[^a-z-])(h|min-h|max-h)-screen([^a-z-]|$)|[^d]100vh"
  "magic-z-index|all|z-\[[0-9]+\]|z-index:[[:space:]]*(9{3,}|[0-9]{4,})"
  "focus-removed|all|outline-none|outline:[[:space:]]*(none|0)([[:space:];]|$)"
  "placeholder-copy|all|lorem ipsum|Feature [0-9]\b|John Doe"
)

n=0
for rule in "${rules[@]}"; do
  name=${rule%%|*}
  rest=${rule#*|}
  scope=${rest%%|*}
  re=${rest#*|}
  targets=()
  for f in "${files[@]}"; do
    case "$scope:$f" in
      markup:*.css | markup:*.scss) ;;
      css:*.css | css:*.scss | markup:* | all:*) targets+=("$f") ;;
    esac
  done
  [ "${#targets[@]}" -gt 0 ] || continue
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    case "$hit" in *"slop: allow"*) continue ;; esac
    file=${hit%%:*}
    after=${hit#*:}
    line=${after%%:*}
    text=${after#*:}
    # A focus ring replaced on the same line is fine (outline-none focus-visible:ring-2).
    if [ "$name" = focus-removed ] && grep -qE 'focus-visible|ring|box-shadow' <<<"$text"; then continue; fi
    printf '%s:%s: %s: %s\n' "$file" "$line" "$name" "${text#"${text%%[![:space:]]*}"}"
    n=$((n + 1))
  done < <(grep -nHiE -- "$re" "${targets[@]}" 2>/dev/null)
done

if [ "$n" -gt 0 ]; then
  echo "FAIL: $n slop finding(s) in ${#files[@]} file(s)"
  exit 1
fi
echo "ok: no slop finding in ${#files[@]} file(s)"
exit 0
