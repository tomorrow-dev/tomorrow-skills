# shellcheck shell=bash
# validate, eval: the bar a hub clears before it ships (ADR 0038). build runs validate on every skill,
# so check fails on a broken one. A hub is any skill not in SKILLS_LEGACY.
#
#   evals/evals.json     {"evals": [{"id", "prompt", "assertions": [{"name", "type", "value"}]}]}
#                        type: contains, not_contains, regex or not_regex, on the answer
#   evals/triggers.json  {"should_trigger": [...], "should_not_trigger": [...]}, near-misses in the second
#
# eval asks a fresh headless session (review.sh's headless_*). Behaviour: each prompt with the hub's
# core and without it; the hub must do at least as well. Triggers: the session gets every skill's
# description and names the one it would load; auto needs >= 0.8 on should_trigger, <= 0.2 on the rest.

# The skills written before ADR 0038, exempt until their hub batch converts them (docs/backlog.md 3.0.0).
SKILLS_LEGACY=" adr debug design docs execute finish frame grill plan ready review spec tdd to-tickets triage
  devops legacy org security ui "
SKILL_MAX_LINES=120
SKILL_MAX_DESC=1024

# skill_errors <skill dir>: one line per problem; nothing when the skill is sound.
skill_errors() {
  local dir=${1%/} md name desc base link
  md=$dir/SKILL.md
  base=$(basename "$dir")
  name=$(fm_get "$md" name)
  desc=$(fm_get "$md" description)
  [ "$name" = "$base" ] || echo "$md: name '$name' is not the folder name '$base'"
  [[ $name =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] && [ "${#name}" -le 64 ] || echo "$md: name is lowercase words joined by hyphens, 64 characters at most"
  [ -n "$desc" ] || echo "$md: no description"
  [ "${#desc}" -le "$SKILL_MAX_DESC" ] || echo "$md: description longer than $SKILL_MAX_DESC characters"
  [ "$(fm_body "$md" | wc -l)" -le "$SKILL_MAX_LINES" ] || echo "$md: more than $SKILL_MAX_LINES lines: move material to references/"
  grep -nwE 'MUST|ALWAYS|NEVER|IMPORTANT|CRITICAL' "$md" | sed "s|^|$md: shouting, keep it for the iron laws: |"
  while IFS= read -r link; do
    [ -e "$dir/$link" ] || echo "$md: broken link $link"
  done < <(skill_links "$dir")
  if [ -d "$dir/references" ] && find "$dir/references" -mindepth 1 -type d | grep -q .; then
    echo "$dir/references: one level deep, no subfolder"
  fi
  [[ " $(tr -s ' \n' '  ' <<<"$SKILLS_LEGACY") " == *" $base "* ]] && return 0
  skill_eval_errors "$dir"
}

# skill_links <skill dir>: the relative links of its markdown files, from the skill's folder.
skill_links() {
  local f rel
  while IFS= read -r f; do
    rel=$(dirname "${f#"$1"/}")
    grep -oE '\]\([^)#:]+\)' "$f" | sed -E 's/^\]\(//; s/\)$//' | while IFS= read -r l; do
      case "$l" in /* | http*) ;; *) [ "$rel" = . ] && echo "$l" || echo "$rel/$l" ;; esac
    done
  done < <(find "$1" -name '*.md' -not -path '*/evals/*')
}

# skill_eval_errors <skill dir>: what a hub lacks among its checklist and evals.
skill_eval_errors() {
  local dir=$1 e=$1/evals/evals.json t=$1/evals/triggers.json
  [ -f "$dir/checklist.md" ] || echo "$dir: no checklist.md (the done criteria)"
  if [ ! -f "$e" ]; then
    echo "$dir: no evals/evals.json"
  elif ! jq -e '(.evals | type == "array" and length > 0) and
      all(.evals[]; (.id | type == "string") and (.prompt | type == "string") and (.assertions | length > 0) and
        all(.assertions[]; (.name | type == "string") and (.value | type == "string") and
          (.type == "contains" or .type == "not_contains" or .type == "regex" or .type == "not_regex")))' "$e" >/dev/null 2>&1; then
    echo "$e: needs evals, each with an id, a prompt and assertions (name, type contains|not_contains|regex|not_regex, value)"
  fi
  if [ ! -f "$t" ]; then
    echo "$dir: no evals/triggers.json"
  elif ! jq -e '(.should_trigger | length >= 8) and (.should_not_trigger | length >= 8)' "$t" >/dev/null 2>&1; then
    echo "$t: needs 8 should_trigger and 8 should_not_trigger prompts at least"
  fi
}

# skill_dirs <root> [names...]: the skill folders of src/, all or the named ones.
skill_dirs() {
  local root=$1 d n
  shift
  for d in "$root"/src/*/skills/*/; do
    [ -f "$d/SKILL.md" ] || continue
    n=$(basename "$d")
    if [ $# -eq 0 ] || [[ " $* " == *" $n "* ]]; then echo "${d%/}"; fi
  done
}

validate_run() {
  local root d errs status=0 count=0
  root=$(cd "$LIB/../.." && pwd)
  [ -d "$root/src" ] || die "validate runs from the tomorrow-skills repository"
  while IFS= read -r d; do
    count=$((count + 1))
    errs=$(skill_errors "$d")
    [ -z "$errs" ] || { echo "$errs"; status=1; }
  done < <(skill_dirs "$root" "$@")
  [ "$count" -gt 0 ] || die "validate: no skill named $*"
  [ "$status" -eq 0 ] && echo "valid: $count skills"
  return "$status"
}

# eval_grade <answer> <assertion json>: 0 when the answer meets it.
eval_grade() {
  local type value
  type=$(jq -r .type <<<"$2")
  value=$(jq -r .value <<<"$2")
  case "$type" in
    contains) grep -qiF -- "$value" <<<"$1" ;;
    not_contains) ! grep -qiF -- "$value" <<<"$1" ;;
    regex) grep -qiE -- "$value" <<<"$1" ;;
    not_regex) ! grep -qiE -- "$value" <<<"$1" ;;
  esac
}

# eval_score <harness> <prompt> <assertions json array>: the assertions met, as "met/total".
eval_score() {
  local answer a met=0 total=0
  answer=$(headless_run "$1" "$2" 2>&1 </dev/null) || true
  while IFS= read -r a; do
    total=$((total + 1))
    eval_grade "$answer" "$a" && met=$((met + 1))
  done < <(jq -c '.[]' <<<"$3")
  echo "$met/$total"
}

eval_behaviour() {
  local dir=$1 harness=$2 core e id prompt asserts with without w=0 wo=0 n=0
  core=$(fm_body "$dir/SKILL.md")
  while IFS= read -r e; do
    id=$(jq -r .id <<<"$e")
    prompt=$(jq -r .prompt <<<"$e")
    asserts=$(jq -c .assertions <<<"$e")
    with=$(eval_score "$harness" "Follow this skill while you answer.

<skill>
$core
</skill>

$prompt" "$asserts")
    without=$(eval_score "$harness" "$prompt" "$asserts")
    echo "  $id: with $with, without $without"
    w=$((w + ${with%/*}))
    wo=$((wo + ${without%/*}))
    n=$((n + ${with#*/}))
  done < <(jq -c '.evals[]' "$dir/evals/evals.json")
  echo "behaviour: with $w/$n, without $wo/$n"
  [ "$w" -ge "$wo" ]
}

# eval_triggers: batched by default, all requests numbered in one prompt per run (about 20 times cheaper);
# --strict asks once per request, which is closer to a real session.
eval_triggers() {
  local dir=$1 harness=$2 runs=$3 root=$4 strict=$5 name catalog d q answer hits_p=0 hits_n=0 tot_p=0 tot_n=0 r i
  local -a prompts kinds
  name=$(basename "$dir")
  catalog=$(while IFS= read -r d; do echo "- $(basename "$d"): $(fm_get "$d/SKILL.md" description)"; done < <(skill_dirs "$root"))
  while IFS=$'\t' read -r d q; do kinds+=("$d"); prompts+=("$q"); done < <(jq -r '
    ([.should_trigger[] | ["p", .]] + [.should_not_trigger[] | ["n", .]]) as $all
    | [range(0; $all | length) | select(. % 2 == 0)] + [range(0; $all | length) | select(. % 2 == 1)]
    | .[] | $all[.] | @tsv' "$dir/evals/triggers.json")
  for ((r = 0; r < runs; r++)); do
    if [ "$strict" = 1 ]; then
      answer=""
      for i in "${!prompts[@]}"; do
        answer+="$((i + 1)): $(headless_run "$harness" "These skills are available:
$catalog

Which one skill, if any, would you load before handling the request below? Answer with its name only, or none.

Request: ${prompts[$i]}" 2>&1 </dev/null | tr '\n' ' ')"$'\n'
      done
    else
      answer=$(headless_run "$harness" "These skills are available:
$catalog

For each numbered request below, which one skill, if any, would you load before handling it? Judge each
request on its own. Answer one line per request, \`<number>: <skill name or none>\`, nothing else.

$(for i in "${!prompts[@]}"; do echo "$((i + 1)). ${prompts[$i]}"; done)" 2>&1 </dev/null) || true
    fi
    for i in "${!prompts[@]}"; do
      d=0
      grep -E "^[^0-9]*$((i + 1))[.:)]" <<<"$answer" | grep -qw -- "$name" && d=1
      if [ "${kinds[$i]}" = p ]; then tot_p=$((tot_p + 1)); hits_p=$((hits_p + d)); else tot_n=$((tot_n + 1)); hits_n=$((hits_n + d)); fi
    done
  done
  echo "triggers: $hits_p/$tot_p on should_trigger (>= 0.8), $hits_n/$tot_n on should_not_trigger (<= 0.2)"
  [ "$hits_p" -ge $(((tot_p * 8 + 9) / 10)) ] && [ "$((hits_n * 10))" -le "$((tot_n * 2))" ]
}

eval_run() {
  local root hub="" harness="" runs=1 only="" strict=0 dir status=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --harness) harness=${2:-}; shift 2 ;;
      --runs) runs=${2:-}; shift 2 ;;
      --behaviour | --triggers) only=${1#--}; shift ;;
      --strict) strict=1; shift ;;
      -*) die "usage: tomorrow-skills eval <hub> [--harness h] [--runs n] [--behaviour|--triggers] [--strict]" ;;
      *) hub=$1; shift ;;
    esac
  done
  [ -n "$hub" ] || die "usage: tomorrow-skills eval <hub> [--harness h] [--runs n] [--behaviour|--triggers] [--strict]"
  [[ $runs =~ ^[1-9][0-9]*$ ]] || die "eval: --runs is a positive number"
  root=$(cd "$LIB/../.." && pwd)
  dir=$(skill_dirs "$root" "$hub" | head -1)
  [ -n "$dir" ] || die "eval: no skill named $hub"
  [ -f "$dir/evals/evals.json" ] && [ -f "$dir/evals/triggers.json" ] || die "eval: $hub has no evals/"
  harness=$(headless_harness "$harness")
  [ "$only" = triggers ] || eval_behaviour "$dir" "$harness" || status=1
  if [ "$only" != behaviour ]; then
    if [ "$(fm_get "$dir/SKILL.md" invocation)" = explicit ] && [ "$only" != triggers ]; then
      echo "triggers: skipped, $hub is explicit (--triggers runs them anyway)"
    else
      eval_triggers "$dir" "$harness" "$runs" "$root" "$strict" || status=1
    fi
  fi
  return "$status"
}
