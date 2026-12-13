#!/usr/bin/env bash
# adr-lint.sh [<dir>] [--base <ref>]
# Lints the architecture decision records in <dir> (default: the first of docs/adr, docs/adrs, docs/decisions,
# docs/architecture/decisions, doc/adr, doc/arch, adr, docs/internal/adr found at the repository root): NNNN-slug.md
# names, no duplicate number, a known status, at least two alternatives, a negative consequence, a superseded ADR
# naming an existing successor. With --base, also an accepted ADR edited or deleted beyond its status since <ref>.
# README, index and template files are not ADRs. Exit: 0 clean; 1 findings; 3 no ADR folder or no ADR; 64 usage.
set -uo pipefail

usage() { sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; }
dir="" base=""
while [ $# -gt 0 ]; do
  case $1 in
    -h | --help) usage; exit 0 ;;
    --base) [ -n "${2:-}" ] || { usage >&2; exit 64; }; base=$2; shift 2 ;;
    -*) usage >&2; exit 64 ;;
    *) [ -z "$dir" ] || { usage >&2; exit 64; }; dir=$1; shift ;;
  esac
done

root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
if [ -z "$dir" ]; then
  for d in docs/adr docs/adrs docs/decisions docs/architecture/decisions doc/adr doc/arch adr docs/internal/adr; do
    [ -d "$root/$d" ] && { dir=$root/$d; break; }
  done
  [ -n "$dir" ] || { echo "skip: no ADR folder (docs/adr, docs/decisions, ...); pass one as an argument"; exit 3; }
fi
[ -d "$dir" ] || { echo "not a folder: $dir" >&2; exit 64; }
if [ -n "$base" ]; then
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "--base needs a git repository" >&2; exit 64; }
  git rev-parse --verify --quiet "$base^{commit}" >/dev/null || { echo "unknown base: $base" >&2; exit 64; }
fi

not_adr() { [[ ${1,,} =~ ^(readme|index|template|adr-template|_template)(\..*)?$ || ${1,,} == template* ]]; }

# status <file>: the first word of the status, lowercased (frontmatter, a Status section, or a "Status:" line).
status() {
  awk '
    NR == 1 && $0 == "---" { fm = 1; next }
    fm && $0 == "---" { fm = 0; next }
    fm && tolower($0) ~ /^status:/ { sub(/^[^:]*:[ \t]*/, ""); print; exit }
    !fm && tolower($0) ~ /^#+[ \t]*status[ \t]*$/ { sec = 1; next }
    sec && /^#/ { sec = 0 }
    sec && NF { sub(/^[-*][ \t]*/, ""); print; exit }
    !fm && tolower($0) ~ /^[-*]?[ \t]*\**status\**:/ { sub(/^[^:]*:[ \t]*\**[ \t]*/, ""); print; exit }
  ' "$1" | tr -d '`*_' | awk '{ print tolower($1) }' | tr -d '.,;'
}

# alternatives <file>: the options listed under an Alternatives / Considered Options heading
# (its subheadings when it has some, its top-level list items otherwise).
alternatives() {
  awk '
    /^#+[ \t]/ {
      n = match($0, /^#+/); lvl = RLENGTH
      if (in_s && lvl <= slvl) in_s = 0
      if (!in_s && tolower($0) ~ /alternative|options/) { in_s = 1; slvl = lvl; next }
      if (in_s && lvl > slvl) heads++
      next
    }
    in_s && /^([-*+]|[0-9]+\.)[ \t]/ { items++ }
    END { print (heads > 0 ? heads : items + 0) }
  ' "$1"
}

# bad_consequence <file>: 0 when a Consequences section names a cost.
bad_consequence() {
  awk '
    /^#+[ \t]/ {
      match($0, /^#+/); lvl = RLENGTH
      if (in_s && lvl <= slvl) in_s = 0
      if (!in_s && tolower($0) ~ /consequence/) { in_s = 1; slvl = lvl; seen = 1; next }
    }
    in_s && tolower($0) ~ /(^|[^a-z])(bad|negative|cost|costs|harder|drawbacks?|downsides?|risks?|against|cons|loses?|lost|slower|complex|complexity|maintain|trade-?offs?|worse|debt|lock-?in|limits?|limited|cannot|can.t|overhead|price|neutral, because|must now|we now have to)([^a-z]|$)/ { found = 1 }
    END { exit(!seen ? 2 : (found ? 0 : 1)) }
  ' "$1"
}

findings=0 count=0
say() { echo "$1"; findings=$((findings + 1)); }
declare -A seen_num=()
nums=" "
for f in "$dir"/*.md; do
  [ -e "$f" ] || continue
  name=$(basename "$f")
  not_adr "$name" && continue
  count=$((count + 1))
  if [[ $name =~ ^([0-9]{4})-[a-z0-9]+(-[a-z0-9]+)*\.md$ ]]; then
    n=${BASH_REMATCH[1]}
    if [ -n "${seen_num[$n]:-}" ]; then say "$f: number $n is also used by ${seen_num[$n]}"; else seen_num[$n]=$name; fi
    nums+="$((10#$n)) "
  else
    say "$f: name it NNNN-lowercase-slug.md (four digits, the next free number)"
  fi
done
[ "$count" -gt 0 ] || { echo "skip: no ADR in $dir"; exit 3; }

for f in "$dir"/*.md; do
  [ -e "$f" ] || continue
  not_adr "$(basename "$f")" && continue
  st=$(status "$f")
  case "$st" in
    proposed | accepted | rejected | deprecated) ;;
    superseded)
      ref=$(grep -ioE 'superseded[-_ ]by[^0-9]{0,40}[0-9]+' "$f" | head -1 | grep -oE '[0-9]+$')
      if [ -z "$ref" ]; then
        say "$f: superseded without naming its successor (superseded-by: NNNN)"
      elif [[ $nums != *" $((10#$ref)) "* ]]; then
        say "$f: superseded by $ref, which is not in $dir"
      fi
      ;;
    "") say "$f: no status (proposed, accepted, rejected, deprecated or superseded)" ;;
    *) say "$f: unknown status '$st' (proposed, accepted, rejected, deprecated or superseded)" ;;
  esac
  alts=$(alternatives "$f")
  [ "$alts" -ge 2 ] || say "$f: $alts alternative(s) listed; a decision needs at least two real options under an Alternatives or Considered Options heading"
  bad_consequence "$f"
  case $? in
    1) say "$f: the Consequences section names no cost; every real decision has one" ;;
    2) say "$f: no Consequences section" ;;
  esac
done

if [ -n "$base" ]; then
  rel=$(cd "$dir" && git rev-parse --show-prefix)
  tmp=$(mktemp)
  trap 'rm -f "$tmp"' EXIT
  while IFS= read -r path; do
    name=$(basename "$path")
    not_adr "$name" && continue
    [[ $name == *.md ]] || continue
    git -C "$root" show "$base:$path" >"$tmp" 2>/dev/null || continue
    st=$(status "$tmp")
    [ "$st" = accepted ] || continue
    if [ ! -e "$root/$path" ]; then
      say "$root/$path: accepted ADR deleted since $base; mark it superseded or deprecated instead"
      continue
    fi
    edits=$(git diff "$base" -- "$root/$path" | grep -E '^[+-]' | grep -vE '^(\+\+\+|---)' |
      grep -viE 'status|supersed|^[+-][[:space:]]*$' || true)
    [ -z "$edits" ] || say "$root/$path: accepted ADR edited beyond its status since $base; write a new ADR that supersedes it"
  done < <(git -C "$root" ls-tree --full-name --name-only "$base" -- "$rel" 2>/dev/null)
fi

echo "$count ADRs checked, $findings finding(s)"
[ "$findings" -eq 0 ]
