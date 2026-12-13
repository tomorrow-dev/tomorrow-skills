# shellcheck shell=bash
# build: generate each harness's package from the one source (ADR 0035 point 5, ADR 0036 point 6).
#
# Source, in src/<plugin>/:
#   plugin.json                 {"description": ..., "tomorrow": {...}}: tomorrow (version 1, tomorrow-code spec 3)
#                               goes to the Claude manifest only, where tmrw reads it
#   skills/<name>/SKILL.md      frontmatter: name, description, invocation (auto or explicit), stacks (copied from
#                               _stacks/<stack>.md to references/stack-<stack>.md), other keys kept; evals/ stays out
#                               harness/<h>.md (claude, opencode, codex) is appended to that package's SKILL.md;
#                               harness/tmrw.md ships in the Claude package, where Tomorrow Code reads it
#   _stacks/<stack>.md          the one source of each stack reference (ADR 0038)
#   agents/<name>.md            frontmatter: name, description, access (read or write), role (reviewer or
#                               security: tomorrow.role, Claude package only)
#   hooks/hooks.json            Claude Code hooks (tmrw reads them too), copied as is
#   opencode/<name>.ts          opencode plugins, copied as is
# Output, all generated, never edited by hand:
#   .claude-plugin/marketplace.json and plugins/<plugin>/   Claude Code (tmrw reads the same package)
#   dist/opencode/<plugin>/{skills,agent,command,plugins}/  opencode
#   dist/codex/<plugin>/                                    Codex CLI plugin (.codex-plugin, skills)
#   docs/reference/                                         the skill, agent and CLI reference (docs.sh)

BUILD_OWNER=tomorrow-dev
BUILD_REPO=https://github.com/tomorrow-dev/tomorrow-skills

# fm_get <file> <key>: the value of a frontmatter key.
fm_get() {
  awk -v k="$2" 'NR == 1 && $0 == "---" { f = 1; next } f && $0 == "---" { exit }
    f && index($0, k ": ") == 1 { print substr($0, length(k) + 3) }' "$1"
}

# fm_rest <file> <key...>: the frontmatter lines whose key is not listed.
fm_rest() {
  local file=$1
  shift
  awk -v drop=" $* " 'NR == 1 && $0 == "---" { f = 1; next } f && $0 == "---" { exit }
    f { k = $0; sub(/:.*/, "", k); if (index(drop, " " k " ") == 0) print }' "$file"
}

# fm_body <file>: the file after its frontmatter.
fm_body() {
  awk 'NR == 1 && $0 == "---" { f = 1; next } f == 1 && $0 == "---" { f = 2; next } f != 1' "$1"
}

# build_skill <src skill dir> <dest skill dir> <harness> <root>
build_skill() {
  local src=$1 dest=$2 harness=$3 root=$4 md=$1/SKILL.md name invocation stack
  name=$(fm_get "$md" name)
  invocation=$(fm_get "$md" invocation)
  [ -n "$name" ] && [ -n "$(fm_get "$md" description)" ] || die "build: $md needs a name and a description"
  case "$invocation" in auto | explicit) ;; *) die "build: $md: invocation is auto or explicit" ;; esac
  mkdir -p "$dest"
  cp -R "$src/." "$dest/"
  rm -rf "$dest/evals" "$dest/harness"
  if [ "$harness" = claude ] && [ -f "$src/harness/tmrw.md" ]; then
    mkdir -p "$dest/harness" && cp "$src/harness/tmrw.md" "$dest/harness/tmrw.md"
  fi
  for stack in $(fm_get "$md" stacks | tr -d '[],'); do
    [ -f "$root/src/_stacks/$stack.md" ] || die "build: $md: no src/_stacks/$stack.md"
    mkdir -p "$dest/references"
    cp "$root/src/_stacks/$stack.md" "$dest/references/stack-$stack.md"
  done
  {
    echo "---"
    fm_rest "$md" invocation stacks
    [ "$harness" = claude ] && [ "$invocation" = explicit ] && echo "disable-model-invocation: true"
    echo "---"
    fm_body "$md"
    [ -f "$src/harness/$harness.md" ] && { echo; cat "$src/harness/$harness.md"; }
  } >"$dest/SKILL.md"
  if [ "$harness" = codex ] && [ "$invocation" = explicit ]; then
    mkdir -p "$dest/agents"
    printf 'policy:\n  allow_implicit_invocation: false\n' >"$dest/agents/openai.yaml"
  fi
  return 0
}

# build_agent <src agent file> <dest file> <harness>
build_agent() {
  local md=$1 dest=$2 harness=$3 access role
  access=$(fm_get "$md" access)
  role=$(fm_get "$md" role)
  case "$access" in read | write) ;; *) die "build: $md: access is read or write" ;; esac
  case "$role" in "" | reviewer | security) ;; *) die "build: $md: role is reviewer or security" ;; esac
  mkdir -p "$(dirname "$dest")"
  {
    echo "---"
    if [ "$harness" = claude ]; then
      echo "name: $(fm_get "$md" name)"
      echo "description: $(fm_get "$md" description)"
      [ "$access" = read ] && echo "tools: Read, Grep, Glob, Bash"
      [ -n "$role" ] && printf 'tomorrow:\n  role: %s\n' "$role"
    else
      echo "description: $(fm_get "$md" description)"
      echo "mode: subagent"
      [ "$access" = read ] && printf 'permission:\n  edit: deny\n'
    fi
    echo "---"
    fm_body "$md"
  } >"$dest"
}

# build_command <src skill dir> <dest file>: an opencode command that loads an explicit skill.
build_command() {
  local md=$1/SKILL.md name
  name=$(fm_get "$md" name)
  mkdir -p "$(dirname "$2")"
  {
    echo "---"
    echo "description: $(fm_get "$md" description)"
    echo "---"
    echo
    echo "Load the \`$name\` skill with the skill tool and follow it."
    echo
    echo "\$ARGUMENTS"
  } >"$2"
}

# build_plugin <root> <out> <plugin>
build_plugin() {
  local root=$1 out=$2 p=$3 src=$1/src/$3 meta s a name errs
  meta=$(jq -c --arg n "$p" --arg v "$VERSION" --arg o "$BUILD_OWNER" --arg r "$BUILD_REPO" \
    '{name: $n, version: $v, description: .description, author: {name: $o}, repository: $r, license: "MIT"}' \
    "$src/plugin.json") || die "build: $src/plugin.json is not valid JSON"

  case $(jq -c '.tomorrow | if . == null then "none" else .version end' "$src/plugin.json") in
  '"none"' | 1) ;;
  *) die "build: $src/plugin.json: tomorrow needs version 1" ;;
  esac
  mkdir -p "$out/plugins/$p/.claude-plugin" "$out/dist/codex/$p/.codex-plugin"
  jq --slurpfile s "$src/plugin.json" '. + {network: {hosts: []}} + ($s[0] | if .tomorrow then {tomorrow} else {} end)' \
    <<<"$meta" >"$out/plugins/$p/.claude-plugin/plugin.json"
  jq '. + {skills: "./skills/"}' <<<"$meta" >"$out/dist/codex/$p/.codex-plugin/plugin.json"
  [ "$p" = tomorrow-skills ] && mkdir -p "$out/plugins/$p/bin" && cp -R "$root/bin/." "$out/plugins/$p/bin/"

  for s in "$src"/skills/*/; do
    [ -f "$s/SKILL.md" ] || continue
    name=$(basename "$s")
    errs=$(skill_errors "$s")
    [ -z "$errs" ] || die "build: invalid skill (tomorrow-skills validate):"$'\n'"$errs"
    build_skill "$s" "$out/plugins/$p/skills/$name" claude "$root"
    build_skill "$s" "$out/dist/opencode/$p/skills/$name" opencode "$root"
    build_skill "$s" "$out/dist/codex/$p/skills/$name" codex "$root"
    [ "$(fm_get "$s/SKILL.md" invocation)" = explicit ] && build_command "$s" "$out/dist/opencode/$p/command/$name.md"
  done
  if [ -d "$src/hooks" ]; then
    cp -R "$src/hooks" "$out/plugins/$p/hooks"
  fi
  for a in "$src"/opencode/*.ts; do
    [ -f "$a" ] || continue
    mkdir -p "$out/dist/opencode/$p/plugins"
    cp "$a" "$out/dist/opencode/$p/plugins/"
  done
  for a in "$src"/agents/*.md; do
    [ -f "$a" ] || continue
    name=$(basename "$a")
    build_agent "$a" "$out/plugins/$p/agents/$name" claude
    build_agent "$a" "$out/dist/opencode/$p/agent/$name" opencode
  done
  return 0
}

# build_into <root> <out>: the whole generated tree of <root>'s src/ under <out>.
build_into() {
  local root=$1 out=$2 p plugins=()
  for p in "$root"/src/*/; do
    [ -f "$p/plugin.json" ] && plugins+=("$(basename "$p")")
  done
  [ "${#plugins[@]}" -gt 0 ] || die "build: no plugin in $root/src"
  for p in "${plugins[@]}"; do build_plugin "$root" "$out" "$p"; done
  mkdir -p "$out/.claude-plugin"
  for p in "${plugins[@]}"; do
    jq -c --arg n "$p" '{name: $n, source: ("./plugins/" + $n), description: .description}' "$root/src/$p/plugin.json"
  done | jq -s --arg o "$BUILD_OWNER" \
    '{name: "tomorrow-skills", owner: {name: $o}, description: "Tomorrow Skills and its modules.", plugins: .}' \
    >"$out/.claude-plugin/marketplace.json"
}

# The generated paths of a root: what build owns.
BUILD_PATHS=(plugins dist .claude-plugin/marketplace.json docs/reference)

build_run() {
  local root tmp p mode=write
  case "${1:-}" in
    "") ;;
    --check) mode=check ;;
    *) die "usage: tomorrow-skills build [--check]" ;;
  esac
  root=$(cd "$LIB/../.." && pwd)
  [ -d "$root/src" ] || die "build: no src/ next to $SELF: build runs from the tomorrow-skills repository"
  tmp=$(mktemp -d)
  # shellcheck disable=SC2064 # expand now: $tmp is local
  trap "rm -rf '$tmp'" RETURN
  build_into "$root" "$tmp"
  docs_into "$root" "$tmp"
  if [ "$mode" = check ]; then
    local drift=0
    for p in "${BUILD_PATHS[@]}"; do
      diff -r "$root/$p" "$tmp/$p" >/dev/null 2>&1 || { echo "drift: $p differs from src/ (run tomorrow-skills build)"; drift=1; }
    done
    return "$drift"
  fi
  for p in "${BUILD_PATHS[@]}"; do
    rm -rf "${root:?}/$p"
    mkdir -p "$(dirname "$root/$p")"
    cp -R "$tmp/$p" "$root/$p"
  done
  echo "built: ${BUILD_PATHS[*]}"
}
