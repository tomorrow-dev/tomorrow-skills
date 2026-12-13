#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

# A copy of the CLI with a fixture src/: build works on the repository that holds the CLI.
sandbox
cp -R "$(dirname "$SM")" bin
mkdir -p src/tomorrow-skills/skills/frame src/tomorrow-skills/skills/commit src/tomorrow-skills/agents
printf '{"description": "The core.", "tomorrow": {"version": 1, "proofs": ["tomorrow-skills check"]}}\n' >src/tomorrow-skills/plugin.json
cat >src/tomorrow-skills/skills/frame/SKILL.md <<'MD'
---
name: frame
description: Frame a change. Use on "cadrons".
invocation: explicit
---

Frame it.
MD
echo "detail" >src/tomorrow-skills/skills/frame/reference.md
cat >src/tomorrow-skills/skills/commit/SKILL.md <<'MD'
---
name: commit
description: Commit atomically.
invocation: auto
allowed-tools: Bash
---

Commit it.
MD
mkdir -p src/tomorrow-skills/skills/commit/evals
echo "- [ ] done: manual" >src/tomorrow-skills/skills/commit/checklist.md
printf '{"evals": [{"id": "a", "prompt": "p", "assertions": [{"name": "n", "type": "contains", "value": "v"}]}]}\n' >src/tomorrow-skills/skills/commit/evals/evals.json
printf '{"should_trigger": [%s], "should_not_trigger": [%s]}\n' "$(printf '"t%s",' 1 2 3 4 5 6 7; echo '"t8"')" \
  "$(printf '"n%s",' 1 2 3 4 5 6 7; echo '"n8"')" >src/tomorrow-skills/skills/commit/evals/triggers.json
cat >src/tomorrow-skills/agents/reviewer.md <<'MD'
---
name: reviewer
description: Reviews a diff in a fresh context.
access: read
role: reviewer
---

Review it.
MD

expect "build succeeds" 0 bin/tomorrow-skills build
OUT=$(cat plugins/tomorrow-skills/skills/frame/SKILL.md)
contains "claude: an explicit skill is not model-invoked" "disable-model-invocation: true"
if grep -q '^invocation:' plugins/tomorrow-skills/skills/frame/SKILL.md; then echo "FAIL  invocation leaks"; FAILS=$((FAILS + 1)); else echo "ok    the invocation key is dropped"; fi
OUT=$(cat plugins/tomorrow-skills/skills/commit/SKILL.md)
contains "other keys are kept" "allowed-tools: Bash"
contains "the body is kept" "Commit it."
expect "sibling files are copied" 0 test -f dist/codex/tomorrow-skills/skills/frame/reference.md
OUT=$(cat dist/codex/tomorrow-skills/skills/frame/agents/openai.yaml)
contains "codex: an explicit skill is not implicit" "allow_implicit_invocation: false"
expect "codex: an auto skill has no policy" 1 test -e dist/codex/tomorrow-skills/skills/commit/agents/openai.yaml
OUT=$(cat dist/opencode/tomorrow-skills/command/frame.md)
contains "opencode: an explicit skill gets a command" "Load the \`frame\` skill"
expect "opencode: an auto skill gets none" 1 test -e dist/opencode/tomorrow-skills/command/commit.md
OUT=$(cat plugins/tomorrow-skills/agents/reviewer.md)
contains "claude: a read agent gets read tools" "tools: Read, Grep, Glob, Bash"
contains "claude: the role is tomorrow.role" "  role: reviewer"
OUT=$(cat dist/opencode/tomorrow-skills/agent/reviewer.md)
contains "opencode: an agent is a subagent" "mode: subagent"
if grep -q 'tomorrow' dist/opencode/tomorrow-skills/agent/reviewer.md; then echo "FAIL  opencode: role leaks"; FAILS=$((FAILS + 1)); else echo "ok    opencode: no tomorrow role"; fi
contains "opencode: a read agent cannot edit" "edit: deny"
OUT=$(jq -r '.plugins[0].source, .version // "none"' .claude-plugin/marketplace.json)
contains "the marketplace lists the plugin" "./plugins/tomorrow-skills"
OUT=$(jq -r .version plugins/tomorrow-skills/.claude-plugin/plugin.json)
contains "the plugin carries the version" "$("$SM" version)"
OUT=$(jq -c .tomorrow plugins/tomorrow-skills/.claude-plugin/plugin.json)
contains "claude: the tomorrow block is in the manifest" '"proofs":["tomorrow-skills check"]'
expect "codex: no tomorrow block" 1 jq -e .tomorrow dist/codex/tomorrow-skills/.codex-plugin/plugin.json
expect "the core plugin ships the CLI" 0 test -x plugins/tomorrow-skills/bin/tomorrow-skills

expect "no drift right after a build" 0 bin/tomorrow-skills build --check
echo "edited" >>plugins/tomorrow-skills/skills/commit/SKILL.md
expect "a hand edit is drift" 1 bin/tomorrow-skills build --check
contains "it names the path" "drift: plugins"

sed -i 's/^invocation: auto$/invocation: sometimes/' src/tomorrow-skills/skills/commit/SKILL.md
expect "a bad invocation fails the build" 1 bin/tomorrow-skills build
contains "and says why" "invocation is auto or explicit"

sed -i 's/^invocation: sometimes$/invocation: auto/' src/tomorrow-skills/skills/commit/SKILL.md
printf '{"description": "The core.", "tomorrow": {"version": 2}}\n' >src/tomorrow-skills/plugin.json
expect "an unknown tomorrow version fails the build" 1 bin/tomorrow-skills build
contains "and says which" "tomorrow needs version 1"
printf '{"description": "The core."}\n' >src/tomorrow-skills/plugin.json
sed -i 's/^role: reviewer$/role: judge/' src/tomorrow-skills/agents/reviewer.md
expect "an unknown role fails the build" 1 bin/tomorrow-skills build
contains "and says why" "role is reviewer or security"

done_testing
