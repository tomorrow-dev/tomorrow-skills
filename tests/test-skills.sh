#!/usr/bin/env bash
# shellcheck source=lib.sh
. "$(dirname "$0")/lib.sh"

# A copy of the CLI with a fixture src/: validate, eval and build work on the repository that holds the CLI.
sandbox
cp -R "$(dirname "$SM")" bin
cli=$PWD/bin/tomorrow-skills
hub=src/tomorrow-skills/skills/hub
mkdir -p "$hub/references" "$hub/evals" "$hub/harness" src/_stacks
printf '{"description": "The core."}\n' >src/tomorrow-skills/plugin.json
cat >"$hub/SKILL.md" <<'MD'
---
name: hub
description: Do the hub thing. Not for other things.
invocation: auto
stacks: [nextjs]
---

Read [the detail](references/detail.md) when it matters.
MD
echo "Sources: x." >"$hub/references/detail.md"
echo "- [ ] it works: manual" >"$hub/checklist.md"
echo "In Tomorrow Code, use the Ticket tool." >"$hub/harness/tmrw.md"
echo "In opencode, use the skill tool." >"$hub/harness/opencode.md"
echo "# Next.js" >src/_stacks/nextjs.md
cat >"$hub/evals/evals.json" <<'JSON'
{"evals": [{"id": "one", "prompt": "say the word", "assertions": [{"name": "says it", "type": "contains", "value": "MAGIC"}]},
  {"id": "two", "prompt": "say it again", "assertions": [{"name": "says it", "type": "contains", "value": "MAGIC"}]}]}
JSON
jq -n '{should_trigger: [range(8) | "do the hub thing \(.)"], should_not_trigger: [range(8) | "unrelated \(.)"]}' >"$hub/evals/triggers.json"

expect "a sound hub is valid" 0 "$cli" validate
contains "and counted" "valid: 1 skills"

expect "build passes on a valid hub" 0 "$cli" build
OUT=$(cat plugins/tomorrow-skills/skills/hub/references/stack-nextjs.md)
contains "as stack-<name>.md" "# Next.js"
expect "evals stay out of the packages" 1 test -e plugins/tomorrow-skills/skills/hub/evals
expect "stacks is not a harness key" 1 grep -q '^stacks:' plugins/tomorrow-skills/skills/hub/SKILL.md
OUT=$(cat dist/opencode/tomorrow-skills/skills/hub/SKILL.md)
contains "an overlay is appended to its harness" "In opencode, use the skill tool."
expect "and only there" 1 grep -q "In opencode" plugins/tomorrow-skills/skills/hub/SKILL.md
expect "the Tomorrow Code overlay ships in the Claude package" 0 test -f plugins/tomorrow-skills/skills/hub/harness/tmrw.md
expect "but not in Codex" 1 test -e dist/codex/tomorrow-skills/skills/hub/harness

# The agent: says MAGIC only when the skill is in the prompt; names the hub only on "hub thing".
mkdir fake
cat >fake/agent <<'SH'
#!/bin/sh
cat >/dev/null
case "$*" in
  *"Which one skill"*) case "$*" in *"Request: do the hub thing"*) echo hub ;; *) echo none ;; esac ;;
  *"For each numbered request"*)
    printf '%s\n' "$*" | sed -nE 's/^([0-9]+)\. do the hub thing.*/\1: hub/p; s/^([0-9]+)\. unrelated.*/\1: none/p' ;;
  *"<skill>"*) echo "MAGIC" ;;
  *) echo "nothing" ;;
esac
SH
chmod +x fake/agent
export TOMORROW_SKILLS_AGENT_CMD="$PWD/fake/agent"
expect "eval passes a hub that helps and triggers well" 0 "$cli" eval hub --runs 1
contains "every eval runs, even when the agent reads stdin" "with 2/2, without 0/2"
contains "trigger scores" "8/8 on should_trigger"
contains "near-misses" "0/8 on should_not_trigger"
expect "strict asks once per request" 0 "$cli" eval hub --triggers --strict
contains "with the same scores" "8/8 on should_trigger"
sed -i 's/^invocation: auto/invocation: explicit/' "$hub/SKILL.md"
expect "an explicit hub skips triggers" 0 "$cli" eval hub
contains "and says so" "skipped, hub is explicit"
sed -i 's/^invocation: explicit/invocation: auto/' "$hub/SKILL.md"
jq '.evals[1].assertions = [{name: "no failure word", type: "not_regex", value: "FAIL(ED|URE)"}]' "$hub/evals/evals.json" >e.tmp && mv e.tmp "$hub/evals/evals.json"
expect "not_regex is a valid assertion type" 0 "$cli" validate
expect "and scores like the other types" 0 "$cli" eval hub --runs 1 --behaviour
contains "a not_regex assertion holds on both sides" "with 2/2, without 1/2"
expect "eval of an unknown hub fails" 1 "$cli" eval nobody

echo "Sources: y." >"$hub/references/other.md"
sed -i 's/description: Do the hub thing. Not for other things./description: Do the hub thing. Not for other things. Do the hub thing again./' "$hub/SKILL.md"
cat >fake/agent <<'SH'
#!/bin/sh
case "$*" in
  *"For each numbered request"*) printf '%s\n' "$*" | sed -nE 's/^([0-9]+)\. .*/\1: hub/p' ;;
  *) echo "nothing" ;;
esac
SH
expect "a hub that triggers on everything fails" 1 "$cli" eval hub --runs 1 --triggers
contains "and says so" "8/8 on should_not_trigger"
expect "a hub that does not help fails" 1 bash -c "cat >fake/agent <<'SH'
#!/bin/sh
case \"\$*\" in *\"<skill>\"*) echo nothing ;; *) echo MAGIC ;; esac
SH
'$cli' eval hub --behaviour"
unset TOMORROW_SKILLS_AGENT_CMD

rm "$hub/evals/triggers.json" "$hub/checklist.md"
echo "See [gone](references/gone.md). You MUST do it." >>"$hub/SKILL.md"
mkdir "$hub/references/deep"
expect "a broken hub is invalid" 1 "$cli" validate hub
contains "without triggers" "no evals/triggers.json"
contains "without a checklist" "no checklist.md"
contains "with a broken link" "broken link references/gone.md"
contains "with shouting" "shouting"
contains "with nested references" "one level deep"
expect "build refuses it" 1 "$cli" build

sed -i 's/^name: hub/name: Other/' "$hub/SKILL.md"
expect "a name that is not the folder is invalid" 1 "$cli" validate hub
contains "and says so" "is not the folder name"

done_testing
